"""Render HTML templates with Jinja2 and convert them to PDF via WeasyPrint."""

from __future__ import annotations

import hashlib
import time
from pathlib import Path
from typing import Any
from urllib.parse import unquote, urlparse

from jinja2 import Environment, FileSystemLoader, select_autoescape
from weasyprint import HTML

try:
    from weasyprint import default_url_fetcher as _legacy_url_fetcher
except ImportError:
    _legacy_url_fetcher = None
    from weasyprint.urls import URLFetcher as _BaseURLFetcher
else:
    _BaseURLFetcher = None

ALLOWED_TEMPLATES = ("invoice", "certificate", "report")

_SRC_DIR = Path(__file__).resolve().parent.parent
_PROJECT_ROOT = _SRC_DIR.parent
_TEMPLATES_DIR = _SRC_DIR / "templates"
_ASSETS_DIR = _TEMPLATES_DIR / "assets"


class TemplateNotFoundError(ValueError):
    """Raised when the requested template name is not supported."""


def _resolve_font_dir() -> Path:
    """Locate the Vietnamese fonts directory locally or inside the Lambda container."""
    local_fonts = _PROJECT_ROOT / "fonts"
    container_fonts = Path("/usr/share/fonts/custom")
    if local_fonts.is_dir() and any(local_fonts.glob("*.ttf")):
        return local_fonts.resolve()
    if container_fonts.is_dir():
        return container_fonts.resolve()
    return local_fonts.resolve()


def _format_vnd(value: Any) -> str:
    """Format numeric currency values using dot thousand separators (e.g. 1.500.000)."""
    try:
        rounded = int(round(float(value)))
    except (TypeError, ValueError):
        return str(value)
    return f"{rounded:,}".replace(",", ".")


def _build_jinja_env() -> Environment:
    env = Environment(
        loader=FileSystemLoader(str(_TEMPLATES_DIR)),
        autoescape=select_autoescape(enabled_extensions=("html", "xml"), default=True),
    )
    env.filters["format_vnd"] = _format_vnd
    return env


def _validate_local_url(url: str, allowed_dirs: tuple[Path, ...]) -> None:
    """Validate that url is an inline data: URI or a file:// URI within allowed_dirs."""
    parsed = urlparse(url)
    if parsed.scheme == "data":
        return
    if parsed.scheme != "file":
        raise ValueError(f"Blocked non-local URL fetch: {url}")

    raw_path = unquote(parsed.path)
    # On Windows, file:///C:/... parses as /C:/... so strip leading slash before drive letter.
    if len(raw_path) >= 3 and raw_path[0] == "/" and raw_path[2] == ":":
        raw_path = raw_path[1:]

    target = Path(raw_path).resolve()
    if not any(d in target.parents or target == d for d in allowed_dirs):
        raise ValueError(f"Blocked file access outside allowed directories: {target}")


def _create_safe_url_fetcher(*allowed_dirs: Path):
    """Allow local font/asset files inside allowed_dirs while blocking SSRF and LFI."""
    allowed_resolved = tuple(d.resolve() for d in allowed_dirs)

    if _legacy_url_fetcher is not None:
        def safe_url_fetcher(url: str, *args: Any, **kwargs: Any):
            _validate_local_url(url, allowed_resolved)
            return _legacy_url_fetcher(url, *args, **kwargs)

        return safe_url_fetcher

    class _RestrictedURLFetcher(_BaseURLFetcher):
        def __init__(self) -> None:
            super().__init__(allowed_protocols={"file", "data"})

        def fetch(self, url: str, headers: dict[str, str] | None = None):
            _validate_local_url(url, allowed_resolved)
            return super().fetch(url, headers=headers)

    return _RestrictedURLFetcher()


_JINJA_ENV = _build_jinja_env()


def render_pdf(template_name: str, data: dict[str, Any]) -> dict[str, Any]:
    """Render a supported HTML template with JSON data to PDF bytes and metrics."""
    if template_name not in ALLOWED_TEMPLATES:
        raise TemplateNotFoundError(
            f"Unsupported template '{template_name}'. Allowed: {', '.join(ALLOWED_TEMPLATES)}"
        )

    if not isinstance(data, dict):
        raise ValueError("'data' must be a JSON object.")

    font_dir = _resolve_font_dir()
    template = _JINJA_ENV.get_template(f"{template_name}.html")

    start = time.perf_counter()
    html_content = template.render(
        data=data,
        font_base_uri=font_dir.as_uri(),
        assets_base_uri=_ASSETS_DIR.as_uri(),
    )
    pdf_bytes = HTML(
        string=html_content,
        base_url=str(_TEMPLATES_DIR),
        url_fetcher=_create_safe_url_fetcher(font_dir, _ASSETS_DIR),
    ).write_pdf()
    render_time_ms = round((time.perf_counter() - start) * 1000, 2)

    return {
        "template": template_name,
        "pdf_bytes": pdf_bytes,
        "render_time_ms": render_time_ms,
        "file_size_bytes": len(pdf_bytes),
        "sha256": hashlib.sha256(pdf_bytes).hexdigest(),
    }
