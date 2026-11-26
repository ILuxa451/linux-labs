FROM python:3.11-slim

LABEL maintainer="azul@devops-lab"

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app.py .

EXPOSE 5000
ENV PORT=5000

CMD ["python", "app.py"]
