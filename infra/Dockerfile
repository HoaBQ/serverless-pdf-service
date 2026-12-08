# AWS Lambda Container Image (Amazon Linux 2023 - Python 3.12)
# Đóng gói WeasyPrint + thư viện hệ thống Pango/Cairo/Fontconfig + Font tiếng Việt
FROM public.ecr.aws/lambda/python:3.12

# Cài đặt thư viện hệ thống cần thiết cho WeasyPrint trên Amazon Linux 2023
RUN dnf install -y \
    pango \
    cairo \
    gdk-pixbuf2 \
    fontconfig \
    harfbuzz \
    libffi \
    glib2 \
    && dnf clean all \
    && rm -rf /var/cache/dnf

# Lambda chỉ cho phép ghi vào /tmp (read-only rootfs); trỏ cache fontconfig/XDG về /tmp
ENV XDG_CACHE_HOME=/tmp \
    FONTCONFIG_PATH=/etc/fonts

# Copy bộ font tiếng Việt (.ttf/.otf) vào hệ thống và làm mới font cache
COPY fonts/ /usr/share/fonts/custom/
RUN fc-cache -fv

# Cài đặt Python dependencies
COPY requirements.txt ${LAMBDA_TASK_ROOT}/
RUN pip install --no-cache-dir -r ${LAMBDA_TASK_ROOT}/requirements.txt

# Copy mã nguồn ứng dụng (src/handler.py, renderer/, storage/, templates/)
COPY src/ ${LAMBDA_TASK_ROOT}/src/

# Entry point cho AWS Lambda Runtime Interface Client (awslambdaric)
CMD ["src.handler.lambda_handler"]
