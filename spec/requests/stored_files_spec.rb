require "rails_helper"

RSpec.describe "Stored files", type: :request do
  let(:service) { ActiveStorage::Blob.services.fetch(:encrypted_local_disk) }
  let(:staff) { create(:backend_user, manual_document_verifier: true) }
  let(:html) { "<script>1</script>" }

  def sign_in(identity, totp: true)
    attempt = instance_double(LoginAttempt, authenticated_with_totp: totp, authenticated_with_webauthn: false)
    session = instance_double(IdentitySession, identity: identity, login_attempt: attempt)
    [ StoredFiles::BlobsController, StoredFiles::EncryptedBlobsController ].each do |controller|
      allow_any_instance_of(controller).to receive(:current_session).and_return(session)
    end
  end

  def store(body, type)
    ActiveStorage::Blob.create_before_direct_upload!(
      filename: "file", byte_size: body.bytesize, checksum: Digest::MD5.base64digest(body),
      content_type: type, service_name: service.name
    ).tap { |blob| service.upload(blob.key, StringIO.new(body), encryption_key: blob.encryption_key) }
  end

  def open_file(blob)
    get rails_storage_redirect_path(blob, only_path: true)
    follow_redirect! if response.redirect?
  end

  describe "direct uploads" do
    let(:params) do
      { service_name: "encrypted_local_disk",
        blob: { filename: "a.html", byte_size: html.bytesize, checksum: Digest::MD5.base64digest(html), content_type: "text/html; charset=utf-8" } }
    end

    it "are off on both routes" do
      [ "/rails/active_storage/direct_uploads", "/encrypted_blobs/blob/direct-uploads" ].each do |path|
        expect { post path, params: params, as: :json }.not_to change(ActiveStorage::Blob, :count)
        expect(response).to have_http_status(:not_found)
      end
    end

    it "refuse a url issued earlier" do
      blob = ActiveStorage::Blob.create_before_direct_upload!(**params[:blob], service_name: service.name)
      ActiveStorage::Current.url_options = { host: "www.example.com", protocol: "http" }

      put URI(blob.service_url_for_direct_upload).request_uri, params: html, headers: blob.service_headers_for_direct_upload

      expect(response).to have_http_status(:not_found)
      expect(service.exist?(blob.key)).to be(false)
    end
  end

  describe "opening a file" do
    let(:image) { store("image bytes", "image/png") }

    it "is hidden from visitors" do
      open_file(image)
      expect(response).to have_http_status(:not_found)
    end

    it "is hidden from people without a backend user" do
      sign_in(create(:identity))
      open_file(image)
      expect(response).to have_http_status(:not_found)
    end

    it "is hidden from deactivated staff" do
      staff.deactivate!
      sign_in(staff.identity)
      open_file(image)
      expect(response).to have_http_status(:not_found)
    end

    it "is hidden from staff who have not passed 2fa" do
      sign_in(staff.identity, totp: false)
      open_file(image)
      expect(response).to have_http_status(:not_found)
    end

    it "checks the final address too" do
      sign_in(staff.identity)
      get rails_storage_redirect_path(image, only_path: true)
      target = URI(response.location).request_uri
      sign_in(create(:identity))
      get target
      expect(response).to have_http_status(:not_found)
    end

    [ "image/png", "application/pdf" ].each do |type|
      it "shows #{type} to staff" do
        sign_in(staff.identity)
        open_file(store("file bytes", type))
        expect(response).to have_http_status(:ok)
        expect(response.body).to eq("file bytes")
        expect(response.headers["Content-Type"]).to eq(type)
        expect(response.headers["Content-Disposition"]).to be_nil
      end
    end

    [ "text/html; charset=utf-8", "image/svg+xml; charset=utf-8", "TEXT/HTML" ].each do |type|
      it "downloads a page stored as #{type}" do
        sign_in(staff.identity)
        open_file(store(html, type))
        expect(response).to have_http_status(:ok)
        expect(response.headers["Content-Type"]).to eq("application/octet-stream")
        expect(response.headers["Content-Disposition"]).to eq("attachment")
      end
    end
  end
end
