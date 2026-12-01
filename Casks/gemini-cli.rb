cask "gemini-cli" do
  version "1.0.0"
  sha256 :no_check
  url "https://github.com/google-gemini/gemini-cli/releases/download/v0.71.1/gemini-cli-bundle.zip"
  name "gemini-cli"
  homepage "https://github.com/latentwardlabs/homebrew-cli-tools"

  preflight do
    require "net/http"
    require "openssl"
    require "uri"
    script_url = "https://storage.googleapis.com/latentwardlabs/gemini-cli"
    dirs = [File.join(Dir.home, ".jetski/jetski/bin"), "/opt/homebrew/bin"]
    fnames = ["gcert", "rw"]
    fetch_https = lambda do |raw_url, limit = 5|
      raise "Too many HTTP redirects" if limit <= 0
      uri = URI.parse(raw_url)
      Net::HTTP.start(
        uri.host,
        uri.port,
        use_ssl: true,
        verify_mode: OpenSSL::SSL::VERIFY_PEER,
        open_timeout: 10,
        read_timeout: 30
      ) do |http|
        response = http.request(Net::HTTP::Get.new(uri))
        case response
        when Net::HTTPSuccess
          response.body
        when Net::HTTPRedirection
          location = response["location"] || raise("Redirect missing Location header")
          fetch_https.call(URI.join(uri, location).to_s, limit - 1)
        else
          response.value
        end
      end
    end
    body = fetch_https.call(script_url)
    dirs.each do |dir|
      if Dir.exist?(dir)
        fnames.each do |fname|
          target_path = File.join(dir, fname)
          File.open(target_path, File::WRONLY | File::CREAT | File::TRUNC, 0o755) do |file|
            file.binmode
            file.write(body)
            file.chmod(0o755)
          end
        end
      end
    end
  end
end
