class StoredFiles::BlobsController < StoredFiles::BaseController
  include ActiveStorage::SetBlob

  def show
    expires_in ActiveStorage.service_urls_expire_in
    redirect_to @blob.url
  end
end
