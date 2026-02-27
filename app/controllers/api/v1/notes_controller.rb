module Api
    module V1
        class NotesController < ApplicationController
            before_action :authenticate_user!

            def index
                render json: notes_filtered, 
                    status: :ok, 
                    each_serializer: IndexNoteSerializer, 
                    adapter: :json,
                    root: :data,
                    meta: pagination_meta(notes_filtered)
            end

            def show
                render json: note, 
                    status: :ok, 
                    serializer: ShowNoteSerializer,
                    adapter: :json,
                    root: :data
            end
            
            def create
                current_user.notes.create!(note_params)
                render json: { message: I18n.t('notes.create.success') }, status: :created
            end

            def index_async
                response = execute_async(RetrieveNotesWorker, current_user.id, index_async_params)
                async_custom_response(response)
            end

            private 

            def note_params
                permitted = params.require(:note).permit(:title, :content, :type)
                permitted[:note_type] = permitted.delete(:type) if permitted[:type].present?
                permitted
            end

            def note
                current_user.notes.find(params.require(:id))
            end
            
            def notes 
                current_user.notes
            end

            def filtering_params
                permitted = params.permit(%i[type order])
                permitted[:note_type] = permitted.delete(:type) if permitted[:type].present?
                permitted.delete(:order)
                permitted
            end

            def order_params
                direction = %w[asc desc].include?(params[:order]) ? params[:order] : 'asc'
                "created_at #{direction}"
            end

            def notes_filtered
                notes
                    .where(filtering_params)
                    .order(order_params)
                    .page(params[:page])
                    .per(params[:page_size] || 5)
            end

            def pagination_meta(collection)
                {
                    current_page: collection.current_page,
                    next_page: collection.next_page,
                    prev_page: collection.prev_page,
                    total_pages: collection.total_pages,
                    total_count: collection.total_count
                }
            end

            def index_async_params
                { author: params.require(:author) }
            end
        end
    end
end
