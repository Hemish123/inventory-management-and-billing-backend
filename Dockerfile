FROM python:3.12-slim

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc libpq-dev && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# collectstatic: use DJANGO_SETTINGS_MODULE implicitly, but skip DB
# by setting a dummy DATABASE_URL. WhiteNoise storage requires DEBUG=False.
RUN AZURE_POSTGRESQL_CONNECTIONSTRING="dbname=x host=localhost user=x password=x" \
    python manage.py collectstatic --noinput || true

EXPOSE 8000

CMD ["gunicorn", "config.wsgi:application", "--bind", "0.0.0.0:8000", "--workers", "3"]
