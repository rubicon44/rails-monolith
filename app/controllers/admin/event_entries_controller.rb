module Admin
  class EventEntriesController < BaseController
    def approve
      event = Event.find(params[:event_id])
      # URL の event_id と申込の id の組み合わせが合わないとき（別のイベントの申込の id を指定したとき）は、見つからない扱い（404）にする
      entry = EventEntry.find_by!(id: params[:id], event_id: event.id)

      # 定員の確認は、イベントが行う（承認は、定員を守るため Event#approve_entry を通す）
      if event.approve_entry(entry)
        redirect_to admin_event_path(event), notice: "#{entry.member.name}さんの申込を承認しました"
      else
        redirect_to admin_event_path(event), alert: entry.errors.full_messages.to_sentence
      end
    end
  end
end
