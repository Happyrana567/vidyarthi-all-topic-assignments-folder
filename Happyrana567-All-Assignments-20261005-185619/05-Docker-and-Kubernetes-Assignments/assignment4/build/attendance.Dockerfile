FROM python:3.11-slim
WORKDIR /attendance
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY attendance_api.py .
# Persist inserts across requests; upstream omits commit/autocommit.
RUN sed -i "s/database=app.config\['MYSQL_DATABASE'\]/database=app.config['MYSQL_DATABASE'], autocommit=True/" attendance_api.py
COPY config.yaml /app/config/config.yaml
EXPOSE 8081
CMD ["gunicorn", "--bind", "0.0.0.0:8081", "attendance_api:app"]
