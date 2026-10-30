class Admin::BaseController < ApplicationController
  before_action :authenticate_tenant!
end
