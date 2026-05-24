# frozen_string_literal: true

require "has_errors"

class Auth::GithubAuthenticator < Auth::ManagedAuthenticator
  def name
    "github"
  end

  def display_name
    "GitHub"
  end

  def provider_url
    "https://github.com"
  end

  def enabled?
    SiteSetting.enable_github_logins
  end

  def after_authenticate(auth_token, existing_account: nil)
    result = super
    return result if result.user
    # If email domain restrictions are configured,
    # pick a secondary email which is allowed
    all_github_emails(auth_token).each do |candidate|
      next if !EmailValidator.allowed?(candidate[:email])
      result.email = candidate[:email]
      result.email_valid = !!candidate[:verified]
      break
    end

    result
  end

  def find_user_by_email(auth_token)
    # Use verified secondary emails to find a match
    all_github_emails(auth_token).each do |candidate|
      next if !candidate[:verified]
      if user = User.find_by_email(candidate[:email])
        return user
      end
    end
    nil
  end

  def all_github_emails(auth_token)
    emails = Array.new(auth_token[:extra][:all_emails])
    primary_email = emails.find { |email| email[:primary] }
    if primary_email
      emails.delete(primary_email)
      emails.unshift(primary_email)
    end
    emails
  end

  def register_middleware(omniauth)
    omniauth.provider :github,
                      setup:
                        lambda { |env|
                          strategy = env["omniauth.strategy"]
                          strategy.options[:client_id] = SiteSetting.github_client_id
                          strategy.options[:client_secret] = SiteSetting.github_client_secret
                        },
                      scope: "user:email"
  end

  # the omniauth-github gem only picks up the primary email if it's verified:
  # https://github.com/omniauth/omniauth-github/blob/0ac46b59ccdabd4cbe5be4a665df269355081915/lib/omniauth/strategies/github.rb#L58-L61
  def primary_email_verified?(auth_token)
    true
  end

  # Override revoke method to call GitHub API and revoke the access token
  def revoke(user, skip_remote: false)
    Rails.logger.info("GitHubAuthenticator: Starting revoke process for user #{user.id}")
    
    association = UserAssociatedAccount.find_by(provider_name: name, user_id: user.id)
    raise Discourse::NotFound if association.nil?
    
    # Get the access token from the association
    access_token = association.credentials&.[]('token')
    
    Rails.logger.info("GitHubAuthenticator: Found access token? #{!!access_token}, skip_remote? #{skip_remote}")
    
    # Call GitHub API to revoke the token if it exists and skip_remote is false
    if access_token && !skip_remote
      begin
        require 'net/http'
        require 'uri'
        
        # GitHub API endpoint to revoke tokens
        uri = URI.parse("https://api.github.com/applications/#{SiteSetting.github_client_id}/token")
        
        Rails.logger.info("GitHubAuthenticator: Sending token revocation request to #{uri}")
        
        # Create the request
        request = Net::HTTP::Delete.new(uri)
        request.basic_auth(SiteSetting.github_client_id, SiteSetting.github_client_secret)
        request['Accept'] = 'application/json'
        request['Content-Type'] = 'application/json'
        request.body = { access_token: access_token }.to_json
        
        # Send the request
        response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) do |http|
          http.request(request)
        end
        
        # Log response
        Rails.logger.info("GitHubAuthenticator: Token revocation response: #{response.code} #{response.body}")
        
        # Log if there's an error
        Rails.logger.warn("GitHub token revocation failed: #{response.body}") unless response.is_a?(Net::HTTPSuccess)
      rescue StandardError => e
        # Log the error but continue with local revocation
        Rails.logger.error("Error revoking GitHub token: #{e.message}")
        Rails.logger.error("Error stack: #{e.backtrace.join("\n")}")
      end
    end
    
    # Call parent method to delete local association
    super(user, skip_remote: true)
    Rails.logger.info("GitHubAuthenticator: Revoke process completed for user #{user.id}")
  end
end
