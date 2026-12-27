require "rails_helper"

RSpec.describe "staff powers outside /backend" do
  let(:staff) { create(:identity).tap { |i| create(:backend_user, identity: i, super_admin: true, program_manager: true) }.reload }
  let(:app) { create(:program, owner_identity: create(:identity)) }
  let(:address) { create(:address, identity: create(:identity)) }

  def admin_reach
    { app: !!ProgramPolicy.new(staff, app).update?, address: !!AddressPolicy.new(staff, address).show?, all_addresses: AddressPolicy::Scope.new(staff, Address).resolve.include?(address) }
  end

  it "holds on an active account with a 2fa session" do
    allow(Current).to receive(:two_factor_session?).and_return(true)
    expect(admin_reach).to eq(app: true, address: true, all_addresses: true)
  end

  it "is gone once the account is deactivated" do
    allow(Current).to receive(:two_factor_session?).and_return(true)
    staff.backend_user.deactivate!
    expect(admin_reach).to eq(app: false, address: false, all_addresses: false)
  end

  it "is gone on a session that skipped 2fa" do
    allow(Current).to receive(:two_factor_session?).and_return(false)
    expect(admin_reach).to eq(app: false, address: false, all_addresses: false)
  end
end
