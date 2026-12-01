require "test_helper"

class PwaTest < ActionDispatch::IntegrationTest
  test "manifest is served without signing in" do
    get pwa_manifest_path(format: :json)
    assert_response :success
    manifest = JSON.parse(response.body)
    assert_equal "standalone", manifest["display"]
    assert_equal "/", manifest["start_url"]
  end

  test "service worker is served without signing in" do
    get pwa_service_worker_path(format: :js)
    assert_response :success
  end
end
