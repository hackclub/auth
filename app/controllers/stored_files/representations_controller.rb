class StoredFiles::RepresentationsController < StoredFiles::BaseController
  include ActiveStorage::SetBlob

  before_action :set_representation

  def show
    expires_in ActiveStorage.service_urls_expire_in
    redirect_to @representation.url
  end

  private

  def set_representation
    @representation = @blob.representation(params[:variation_key]).processed
  rescue ActiveSupport::MessageVerifier::InvalidSignature
    head :not_found
  end
end
