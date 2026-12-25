# the encryption gem's streaming endpoint, behind the staff gate and with its headers fixed. the gem
# drops the disposition rails asks for, and rails only forces binary on exact type matches, so a
# blob stored as "text/html; charset=utf-8" streamed out as a page on our origin
class StoredFiles::EncryptedBlobsController < ActiveStorageEncryption::EncryptedBlobProxyController
  include StaffOnlyFiles

  after_action :download_unless_inline_type

  private

  def download_unless_inline_type
    return unless response.successful?

    response.headers["X-Content-Type-Options"] = "nosniff"
    return if response.media_type&.downcase.in?(VerificationCase::Document::ALLOWED_CONTENT_TYPES)

    response.headers["Content-Type"] = "application/octet-stream"
    response.headers["Content-Disposition"] = "attachment"
  end
end
