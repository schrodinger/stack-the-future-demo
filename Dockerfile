FROM ubuntu:latest

ENV PORT=8000

EXPOSE ${PORT}

# Install python and RDKit DLLs
RUN apt update && \
    apt upgrade -y && \
    apt install -y software-properties-common libxrender1 libxext6
RUN add-apt-repository ppa:deadsnakes/ppa
RUN apt update && apt install -y python3-pip python3-venv
RUN update-alternatives --install /usr/bin/python python /usr/bin/python3.12 1

WORKDIR /app

# Copy application source
COPY static static
COPY templates templates
COPY app.py chemistry.py requirements.txt smiles.txt ./

# Set up Python virtual environment
RUN python -m venv /app/.venv
ENV PATH="/app/.venv/bin:$PATH"

RUN pip install -r requirements.txt

ENTRYPOINT gunicorn --bind 0.0.0.0:$PORT --workers 2 app:app
