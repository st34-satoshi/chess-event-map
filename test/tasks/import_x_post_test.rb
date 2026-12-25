require "test_helper"
require "rake"

class ImportXPostTaskTest < ActiveSupport::TestCase
  test "legacy scheduler leaves pending posts for Codex without calling Claude" do
    post = x_posts(:one)
    post.update!(text: "次回は今年最後のSCC 12月27日", posted_at: Time.current)
    Rake.with_application do
      load Rails.root.join("lib/tasks/import_x_post.rake")
      Rake::Task.define_task(:environment)
      stub_class_method(Claude::Client, :request, ->(**) { flunk "unexpected Claude request" }) do
        assert_no_difference([ "Event.count", "Place.count" ]) do
          capture_io { Rake::Task["import_x_post:save_events"].invoke }
        end
      end
    end
    assert post.reload.pending?
  end
end
