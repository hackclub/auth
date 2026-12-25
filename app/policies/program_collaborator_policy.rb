# frozen_string_literal: true

class ProgramCollaboratorPolicy < ApplicationPolicy
  include IdentityAware

  def accept?
    record.pending? && belongs_to_user?
  end

  def decline?
    record.pending? && belongs_to_user?
  end

  def cancel? = manage_collaborators?

  def remove? = manage_collaborators?

  private

  def belongs_to_user?
    record.identity_id == user.id ||
      (record.identity_id.nil? && record.invited_email == user.primary_email)
  end

  def manage_collaborators?
    program = record.program
    program.owner_identity_id == user.id || admin?
  end

  def admin?
    program_manager? || super_admin?
  end
end
