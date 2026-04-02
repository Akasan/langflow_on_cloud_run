FROM ghcr.io/astral-sh/uv:python3.12-bookworm-slim

WORKDIR /app
RUN uv init langflow_on_cloud_run -p 3.12
WORKDIR /app/langflow_on_cloud_run
RUN uv add langflow

EXPOSE 7860
ENV PATH="/app/langflow_on_cloud_run/.venv/bin:$PATH"
CMD ["langflow", "run", "--host", "0.0.0.0", "--port", "7860"]
