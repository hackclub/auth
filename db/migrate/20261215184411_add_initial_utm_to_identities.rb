class AddInitialUtmToIdentities < ActiveRecord::Migration[8.1]
  def change
    add_column :identities, :initial_utm, :jsonb
  end
end
