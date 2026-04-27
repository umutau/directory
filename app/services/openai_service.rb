require "net/http"
require "json"

class OpenaiService
  OPENAI_BASE_URL = "https://api.openai.com/v1".freeze

  def initialize(
    api_key: ENV["OPENAI_API_KEY"] || Rails.application.credentials.dig(:openai, :api_key),
    model: ENV.fetch("OPENAI_MODEL", "gpt-4o-mini")
  )
    @api_key = api_key.to_s
    @model = model
  end

  # Translates a natural-language request into a structured filter hash for Places.
  #
  # Returns a hash like:
  # { "q"=>"pizza", "city"=>"Istanbul", "confirmed"=>"false", "category_name"=>"Food", "limit"=>20 }
  #
  def places_filter_from_text(text)
    raise "Missing OPENAI_API_KEY (or credentials.openai.api_key)" if @api_key.blank?

    schema = {
      type: "object",
      additionalProperties: false,
      properties: {
        q: { type: ["string", "null"], description: "Free text query" },
        city: { type: ["string", "null"], description: "City filter if requested" },
        category_name: { type: ["string", "null"], description: "Category name if requested" },
        limit: { type: "integer", minimum: 1, maximum: 100, description: "Max results" }
      },
      required: ["q", "city", "category_name", "limit"]
    }

    user = <<~USR
      User request: #{text}
    USR

    json = chat_json(system: places_filter_prompt(text), user:, schema:)
    json
  end

  private

  def places_filter_prompt(user_input)
    <<~PROMPT
      Extract structured filters from the user query.
  
      Valid categories (strict whitelist):
      #{categories_text}
  
      Rules:
      - You MUST ONLY use one of the values from the whitelist for `category_name`.
      - If no category matches, set `category_name` to null.
      - Normalize category words to match the whitelist exactly (e.g. "doctors" → "doctor").
      - If `category_name` is set, set `q` to null unless there are extra descriptive words.
      - Extract city names if present.
      - If no category is found, use `q` for free text search.
      - Always return all fields.
  
      User query: #{user_input.inspect}
    PROMPT
  end

  def categories_text
    Rails.cache.fetch("categories_text", version: Category.maximum(:updated_at)) do
      Category.pluck(:name).join(", ") || "None"
    end
  end

  def chat_json(system:, user:, schema:)
    uri = URI("#{OPENAI_BASE_URL}/chat/completions")
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true

    body = {
      model: @model,
      temperature: 0.0,
      response_format: {
        type: "json_schema",
        json_schema: {
          name: "places_filter",
          schema: schema,
          strict: true
        }
      },
      messages: [
        { role: "system", content: system },
        { role: "user", content: user }
      ]
    }

    req = Net::HTTP::Post.new(uri)
    req["Authorization"] = "Bearer #{@api_key}"
    req["Content-Type"] = "application/json"
    req.body = JSON.generate(body)

    res = http.request(req)
    raise "OpenAI error #{res.code}: #{res.body}" unless res.is_a?(Net::HTTPSuccess)

    payload = JSON.parse(res.body)
    content = payload.dig("choices", 0, "message", "content").to_s
    JSON.parse(content)
  rescue JSON::ParserError => e
    raise "OpenAI returned invalid JSON: #{e.message}"
  end
end

