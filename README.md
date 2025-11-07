# Crawl4AI Docker Demonstration

This repository demonstrates how to run [Crawl4AI](https://github.com/unclecode/crawl4ai) in a Docker container and use its API to crawl websites with assistance from Large Language Models (LLMs).

## Overview

Crawl4AI is a powerful web crawling and data extraction tool that leverages LLMs to intelligently extract and structure content from websites. This demo shows how to:

- Run Crawl4AI in a Docker container
- Configure custom settings via `config.yml`
- Use LLM-powered extraction with various providers (Gemini, OpenAI, etc.)
- Extract structured data using schema-based extraction
- Handle both synchronous and asynchronous crawling workflows

## Prerequisites

- Docker installed on your system
- An LLM API key (Gemini or OpenAI)

## Setup

### 1. Clone the Repository

```bash
git clone https://github.com/hingyeung/crawl4ai-docker-demo
cd crawl4ai-docker-demo
```

### 2. Configure Environment Variables

Create a `.llm.env` file from the example:

```bash
cp .llm.env.example .llm.env
```

Edit `.llm.env` and add your API key:

```env
LLM_API_KEY=your-actual-api-key-here
LLM_PROVIDER=gemini/gemini-2.0-flash
```

**Supported Providers:**
- `gemini/gemini-2.0-flash` - Fast and cost-effective
- `gemini/gemini-1.5-pro` - More capable model
- `openai/gpt-4` - OpenAI's flagship model
- `openai/gpt-3.5-turbo` - Faster, more affordable option

### 3. Customise Configuration (Optional)

Edit `config.yml` to customise:
- API server port and host
- LLM provider settings
- Browser and crawler behaviour
- Rate limiting and security settings
- Logging and observability options

### 4. Start the Container

```bash
docker compose up
```

Or use docker run directly:

```bash
docker run --rm -p 11235:11235 \
  --name crawl4ai \
  --env-file .llm.env \
  --shm-size=1g \
  -v $(pwd)/config.yml:/app/config.yml \
  unclecode/crawl4ai:latest
```

**Note:** The port in the docker run command should match the port in your `config.yml` (default: 11235).

### 5. Access the Playground

Visit the interactive playground at: http://localhost:11235/playground/

## API Endpoints

### 1. Synchronous Markdown Extraction with LLM

Extract and analyse content from a webpage using an LLM.

**Endpoint:** `POST /md`

**Example Request:**

```json
{
  "url": "https://example.com",
  "f": "llm",
  "q": "Summarise the content of this page",
  "temperature": 0.2
}
```

**Parameters:**
- `url` (string, required): The webpage URL to crawl
- `f` (string): Format - use `"llm"` for LLM-powered extraction
- `q` (string): Your question or instruction for the LLM
- `temperature` (number): LLM temperature (0.0-1.0, lower = more deterministic)

**Response:**

```json
{
  "url": "https://example.com",
  "filter": "llm",
  "query": "summarise the content of this page",
  "cache": "0",
  "markdown": "# Example Domain\n\nThis domain is for use in documentation examples without needing permission. Avoid use in operations. [Learn more](https://iana.org/domains/example)\n",
  "success": true
}
```

**Use Case:** Quick content summarisation, analysis, or question answering about a webpage.

### 2. Asynchronous LLM Schema Extraction

Submit a crawling job with structured schema extraction. Perfect for extracting specific data fields from websites.

**Endpoint:** `POST /llm/job`

**Example Request - Article Extraction:**

```json
{
  "url": "https://example.com/article",
  "q": "Extract the article title, author, publication date, and main points",
  "schema": "{\"title\": \"string\", \"author\": \"string\", \"date\": \"string\", \"points\": [\"string\"]}",
  "cache": false
}
```

**Example Request - E-commerce Price Checking:**

```json
{
  "url": "https://www.coles.com.au/product/coca-cola-classic-soft-drink-bottle-1.25l-123011",
  "q": "Extract the product name, current price, whether it is on discount. If the product is on discount, include the original price and the amount saved",
  "schema": "{\"product_name\": \"string\", \"current_price\": \"float\", \"original_price\": \"float\", \"on_discount\": \"boolean\", \"amount_saved\": \"float\"}",
  "cache": false
}
```

**Parameters:**
- `url` (string, required): The webpage URL to crawl
- `q` (string, required): Detailed instructions for what to extract
- `schema` (string, required): JSON schema defining the structure of the extracted data
- `cache` (boolean): Whether to use cached results if available

**Response:**

```json
{
  "task_id": "llm_1762501619_281473066444384",
  "status": "processing",
  "url": "https://example.com/article",
  "_links": {
    "self": {
      "href": "http://localhost:11235/llm/llm_1762501619_281473066444384"
    },
    "status": {
      "href": "http://localhost:11235/llm/llm_1762501619_281473066444384"
    }
  }
}
```

The response includes a `task_id` that you'll use to check the job status and retrieve results.

**Use Cases:**
- Extracting product information from e-commerce sites
- Scraping article metadata (title, author, date, etc.)
- Collecting structured data from multiple pages
- Building datasets for analysis

### 3. Get Job Status and Results

Retrieve the status and results of an asynchronous LLM job.

**Endpoint:** `GET /llm/job/:task_id`

**Example Request:**

```bash
curl http://localhost:11235/llm/job/llm_1762502328_281472767451328
```

**Response (Completed Job):**

```json
{
  "task_id": "llm_1762502328_281472767451328",
  "status": "completed",
  "created_at": "2025-11-07T07:58:48.690678",
  "url": "https://www.coles.com.au/product/coca-cola-classic-soft-drink-bottle-1.25l-123011",
  "_links": {
    "self": {
      "href": "http://localhost:11235//llm/llm_1762502328_281472767451328"
    },
    "refresh": {
      "href": "http://localhost:11235//llm/llm_1762502328_281472767451328"
    }
  },
  "result": [
    {
      "product_name": "Coca-Cola Classic Soft Drink Bottle | 1.25L",
      "current_price": 2,
      "original_price": 4,
      "on_discount": true,
      "amount_saved": 2,
      "error": false
    },
    {
      "product_name": "Fanta Orange Soft Drink | 1.25L",
      "current_price": 2,
      "original_price": 4,
      "on_discount": true,
      "amount_saved": 2,
      "error": false
    }
  ]
}
```

**Note:** The `result` field contains an array of extracted data matching your schema. The LLM may extract multiple items if found on the page.

**Possible Statuses:**
- `processing`: Job is being executed
- `completed`: Job finished successfully
- `failed`: Job encountered an error

## Example Use Cases

### 1. Content Summarisation

Quickly summarise blog posts, news articles, or documentation:

```bash
curl -X POST http://localhost:11235/md \
  -H "Content-Type: application/json" \
  -d '{
    "url": "https://example.com/blog-post",
    "f": "llm",
    "q": "Provide a 3-sentence summary of this article"
  }'
```

### 2. Competitive Price Monitoring

Monitor competitor prices for products:

```bash
curl -X POST http://localhost:11235/llm/job \
  -H "Content-Type: application/json" \
  -d '{
    "url": "https://shop.example.com/product/12345",
    "q": "Extract product name, price, and availability status",
    "schema": "{\"name\": \"string\", \"price\": \"float\", \"in_stock\": \"boolean\"}"
  }'
```

### 3. News Article Scraping

Extract structured data from news articles for aggregation:

```bash
curl -X POST http://localhost:11235/llm/job \
  -H "Content-Type: application/json" \
  -d '{
    "url": "https://news.example.com/article/2024/01/15/story",
    "q": "Extract headline, author, publish date, and key quotes",
    "schema": "{\"headline\": \"string\", \"author\": \"string\", \"date\": \"string\", \"quotes\": [\"string\"]}"
  }'
```

## Configuration Reference

The `config.yml` file supports extensive customisation:

### App Settings
- `port`: API server port (default: 11235)
- `host`: Bind address (default: 0.0.0.0)
- `workers`: Number of worker processes

### LLM Settings
- `provider`: Default LLM provider and model
- API key can be set via `LLM_API_KEY` environment variable

### Crawler Settings
- `max_pages`: Maximum concurrent pages (default: 40)
- `headless`: Run browser in headless mode
- `text_mode`: Optimise for text extraction
- Browser arguments for stability in Docker

### Rate Limiting
- `default_limit`: Requests per time period
- `storage_uri`: Memory or Redis backend

See the official [Crawl4AI Docker documentation](https://github.com/unclecode/crawl4ai/tree/main/deploy/docker) for complete configuration options.

## Troubleshooting

### Container Won't Start

- Ensure the port in your `config.yml` matches the port mapping in your docker command
- Check that the port isn't already in use: `lsof -i :11235`

### LLM Features Not Working

- Verify your `LLM_API_KEY` is correctly set in `.llm.env`
- Check the container logs: `docker logs crawl4ai`
- Ensure your API key has sufficient quota/credits

### Out of Memory Errors

- Increase `--shm-size` to 2g or higher
- Reduce `max_pages` in `config.yml`
- Consider using a machine with more RAM

## Resources

- [Crawl4AI GitHub Repository](https://github.com/unclecode/crawl4ai)
- [Crawl4AI Docker Documentation](https://github.com/unclecode/crawl4ai/tree/main/deploy/docker)
- [API Documentation](http://localhost:11235/docs) (when container is running)

