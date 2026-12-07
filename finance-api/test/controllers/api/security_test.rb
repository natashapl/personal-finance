require "test_helper"

class Api::SecurityTest < ActionDispatch::IntegrationTest
  self.use_transactional_tests = true
  self.fixture_table_names = []

  setup do
    @user = User.create!(name: "Owner", email: "owner@example.com", password: "password123")
    @other = User.create!(name: "Other", email: "other@example.com", password: "password123")
    @demo = User.create!(name: "Demo", email: "demo@example.com", password: "password123", is_demo: true)
    @pot = @other.pots.create!(name: "Private", target_amount: 100, saved_amount: 20, theme_color: "#123456")
  end

  test "login and token authentication use the existing user" do
    post "/api/auth/login", params: { email: @user.email, password: "password123" }, as: :json
    assert_response :success
    token = response.parsed_body.fetch("token")
    get "/api/auth/me", headers: { "Authorization" => "Bearer #{token}" }
    assert_response :success
    assert_equal @user.id, response.parsed_body.dig("user", "id")
  end

  test "users cannot modify another user's pot" do
    token = JsonWebToken.encode(user_id: @user.id)
    patch "/api/pots/#{@pot.id}", params: { add_amount: 10 }, headers: { "Authorization" => "Bearer #{token}" }, as: :json
    assert_response :not_found
    assert_equal 20, @pot.reload.saved_amount
  end

  test "demo user cannot create a pot through the API" do
    token = JsonWebToken.encode(user_id: @demo.id)
    post "/api/pots", params: { pot: { name: "New", target_amount: 100, theme_color: "#123456" } }, headers: { "Authorization" => "Bearer #{token}" }, as: :json
    assert_response :forbidden
    assert_empty @demo.pots
  end
end
