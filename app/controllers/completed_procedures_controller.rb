class CompletedProceduresController < ApplicationController
  def index
    @completed_procedures = CompletedProcedure
      .includes(:patient)
      .where(practice: current_practice)
      .order(procedure_date: :desc)
  end

  def bulk_import
    file = params[:file]

    if file.blank?
      redirect_to root_path, alert: "Please select a CSV file before uploading."
      return
    end

    unless file.content_type == "text/csv" || file.original_filename.ends_with?(".csv")
      redirect_to root_path, alert: "File must be a CSV."
      return
    end

    results = CompletedProcedure.import_from_csv(file, current_practice)

    if results[:errors].zero?
      redirect_to root_path, notice: "Successfully imported #{results[:success]} procedure(s)."
    else
      redirect_to root_path, alert: "Imported #{results[:success]} procedure(s) with #{results[:errors]} error(s). Check that all rows have valid data."
    end
  end
end
