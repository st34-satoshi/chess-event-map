require "test_helper"

class NotifySlackOfXPostReviewJobTest < ActiveJob::TestCase
  test "only entering save_failed queues a review notification" do
    post = x_posts(:one)
    assert_enqueued_with(job: NotifySlackOfXPostReviewJob, args: [ post.id ]) { post.save_failed! }
    assert_no_enqueued_jobs do
      post.update!(text: "補足情報")
      post.detected!
      post.already_exists!
      post.no_event!
      post.pending!
    end
  end

  test "reports the post once and skips resolved reviews" do
    post = x_posts(:one)
    messages = []
    stub_class_method(SlackNotifier, :notify, ->(text) { messages << text }) do
      post.save_failed!
      NotifySlackOfXPostReviewJob.perform_now(post.id)
      post.detected!
      NotifySlackOfXPostReviewJob.perform_now(post.id)
    end

    assert_equal 1, messages.size
    assert_includes messages.first, post.url
    assert_includes messages.first, post.x_account.at_name
  end
end
