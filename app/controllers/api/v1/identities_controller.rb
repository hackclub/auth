module API
  module V1
    class IdentitiesController < ApplicationController
      def me
        @identity = current_identity
        raise ActiveRecord::RecordNotFound unless current_identity
        render :me
      end

      def show
        raise Pundit::NotAuthorizedError unless acting_as_program
        @identity = ident_scope.includes(:access_tokens, :addresses, :verifications).find_by_public_id!(params[:id])
        render :show
      end

      def set_slack_id
        raise Pundit::NotAuthorizedError unless acting_as_program && current_scopes.include?("set_slack_id")
        @identity = ident_scope.find_by_public_id!(params[:id])

        if @identity.slack_id.present?
          return render json: { message: "slack already associated?" }
        end

        @identity.update!(slack_id: params.require(:slack_id))
        @identity.create_activity(key: "identity.set_slack_id", owner: current_program)
        render :show
      end

      # Finds an identity whether or not it has authorized the program, so it needs
      # its own scope and every hit is logged on the identity. Exact matches only.
      # A miss is a 200 with a null identity: a 404 would look like a missing route.
      def lookup
        raise Pundit::NotAuthorizedError unless acting_as_program && current_scopes.include?("identity_lookup")

        slack_id = params[:slack_id].to_s.strip.presence
        email = params[:email].to_s.strip.downcase.presence
        raise ActionController::ParameterMissing, "slack_id or email" unless slack_id || email

        if slack_id && (@identity = Identity.find_by(slack_id:))
          @matched_by = "slack_id"
        elsif email && (@identity = Identity.find_by(primary_email: email))
          @matched_by = "email"
        end

        @identity&.create_activity(key: "identity.api_lookup", owner: current_program, parameters: { matched_by: @matched_by })
        render :lookup
      end

      def index
        raise Pundit::NotAuthorizedError unless acting_as_program
        @identities = ident_scope.includes(:access_tokens, :addresses, :verifications)
          .page(params[:page]).per((params[:per_page]&.to_i || 100).clamp(1, 100))
        render :index
      end

      private

      def ident_scope = current_program.identities
    end
  end
end
