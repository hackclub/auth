# stands in for ActiveStorage::BaseController, whose routes are off (config.active_storage.draw_routes)
class StoredFiles::BaseController < ActionController::Base
  include ActiveStorage::SetCurrent
  include StaffOnlyFiles
end
