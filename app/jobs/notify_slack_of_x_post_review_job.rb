class NotifySlackOfXPostReviewJob < ApplicationJob
  def perform(post_id)
    post = XPost.save_failed.find_by(id: post_id)
    return unless post

    SlackNotifier.notify(<<~TEXT.chomp)
      【チェスイベントマップ】X投稿のイベント判定を保留しました。開催情報を確認してください。
      @#{post.x_account.at_name} (#{post.public_uid})
      #{post.url}
    TEXT
  end
end
