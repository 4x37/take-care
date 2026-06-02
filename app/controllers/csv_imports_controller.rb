class CsvImportsController < ApplicationController
  before_action :set_import, only: [:show, :update]

  def new
    @csv_import = CsvImport.new
  end

  def create
    file = params.dig(:csv_import, :file)
    return redirect_to new_csv_import_path, alert: "Please select a file." if file.blank?

    @csv_import = CsvImport.create!(
      practice:  current_practice,
      uploaded_by: current_user,
      file:      file
    )

    CsvValidationService.new(@csv_import).call

    redirect_to csv_import_path(@csv_import)
  end

  def show
    @valid_rows   = @csv_import.rows.select(&:valid?)
    @invalid_rows = @csv_import.rows.reject(&:valid?)
  end

  def update
    return redirect_to csv_import_path(@csv_import), alert: "Already imported." if @csv_import.imported?

    @csv_import.rows.select(&:valid?).each do |row|
      current_practice.completed_procedures.create!(row.to_procedure_attributes)
    end

    @csv_import.update!(imported: true, imported_at: Time.current)
    redirect_to completed_procedures_path, notice: "#{@csv_import.rows.count(&:valid?)} patients imported."
  end

  private

  def set_import
    @csv_import = CsvImport.where(practice: current_practice).find(params[:id])
  end
end
