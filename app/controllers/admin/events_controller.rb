module Admin
  class EventsController < BaseController
    def index
      render locals: { events: Event.order(held_start_at: :desc) }
    end

    def show
      event = Event.find(params[:id])
      # 一覧に会員名と性別を出すので、includes で会員をまとめて読み込む（申込ごとに会員を読む N+1 を防ぐ）
      entries = EventEntry.where(event_id: event.id).includes(:member).order(:created_at)
      render locals: { event: event, entries: entries }
    end

    def new
      render locals: { event: Event.new }
    end

    def create
      # 作成者は、書き換えを防ぐためフォームから受け取らない
      event = Event.new(event_params.merge(administrator_id: current_administrator.id))

      if event.save
        redirect_to admin_events_path, notice: "イベントを作成しました"
      else
        render :new, locals: { event: event }, status: :unprocessable_entity
      end
    end

    private

    # 進行状態と作成者は、書き換えを防ぐため受け取らない（いきなり「開始」にしたり、別の管理者を作成者にしたりできないようにする）
    def event_params
      params.expect(event: [
        :title, :description, :venue_address, :male_capacity, :female_capacity,
        :entry_start_at, :entry_end_at, :held_start_at, :held_end_at
      ])
    end
  end
end
