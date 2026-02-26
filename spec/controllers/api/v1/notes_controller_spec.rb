require 'rails_helper'

describe Api::V1::NotesController, type: :controller do
    describe 'GET #index' do
        let(:user_notes) { create_list(:note, 5, user: user) }

        context 'when there is a user logged in' do
            include_context 'with authenticated user'

            let(:expected_data) do
                ActiveModel::Serializer::CollectionSerializer.new(notes_expected, serializer: IndexNoteSerializer).to_json
            end

            context 'when fetching all the notes for user' do
                let(:notes_expected) { user_notes }

                before do 
                    expected_data
                    get :index 
                end

                it 'responds with the expected notes json' do
                    expect(response_body['data'].to_json).to eq(expected_data)
                end

                it_behaves_like 'a paginated response', 1, 1, 5

                it 'responds with 200 status' do
                    expect(response).to have_http_status(:ok)
                end
            end

            context 'when fetching notes with page and page size params' do
                let(:page)            { 2 }
                let(:page_size)       { 2 }
                let(:notes_expected) { user_notes[2..3] }

                before do 
                    expected_data
                    get :index, params: { page: page, page_size: page_size } 
                end

                it 'responds with the expected notes' do
                    expect(response_body['data'].to_json).to eq(expected_data)
                end

                it_behaves_like 'a paginated response', 2, 3, 5

                it 'responds with 200 status' do
                    expect(response).to have_http_status(:ok)
                end
            end

            context 'when fetching notes using filters' do
                let(:note_type) { 'review' }

                let(:notes_custom) { create_list(:note, 2, user: user, note_type: note_type) }
                let(:notes_expected) { notes_custom }

                before do
                    expected_data
                    get :index, params: { note_type: note_type }
                end

                it 'responds with expected notes' do
                    expect(response_body['data'].to_json).to eq(expected_data)
                end

                it_behaves_like 'a paginated response', 1, 1, 2

                it 'responds with 200 status' do
                    expect(response).to have_http_status(:ok)
                end
            end
        end

        context 'when there is not a user logged in' do
            context 'when fetching all the notes for user' do
                before { get :index }

                it_behaves_like 'unauthorized'
            end
        end
    end

    describe 'GET #show' do
        context 'when there is a user logged in' do
            include_context 'with authenticated user'

            let(:expected_data) { ShowNoteSerializer.new(note, root: false).to_json }

            context 'when fetching a valid note' do
                let(:note) { create(:note, user: user) }

                before { get :show, params: { id: note.id } }

                it 'responds with the note json' do
                    expect(response_body['data'].to_json).to eq(expected_data)
                end

                it 'responds with 200 status' do
                    expect(response).to have_http_status(:ok)
                end
            end

            context 'when fetching an invalid note' do
                before { get :show, params: { id: Faker::Number.number } }

                it 'responds with 404 status' do
                    expect(response).to have_http_status(:not_found)
                end
            end
        end

        context 'when there is not a user logged in' do
            context 'when fetching a note' do
                before { get :show, params: { id: Faker::Number.number } }

                it_behaves_like 'unauthorized'
            end
        end
    end

    describe 'POST #create' do
        let(:note_params) do
            {
                title: 'New Note',
                content: 'New content',
                type: 'review'
            }
        end

        context 'when there is a user logged in' do
            include_context 'with authenticated user'

            context 'with valid parameters' do
                before { post :create, params: { note: note_params } }

                it 'responds with 201 status' do
                    expect(response).to have_http_status(:created)
                end

                it 'creates a new note' do
                    expect(user.notes.count).to eq(1)
                end

                it 'responds with the success message' do
                    expect(response_body['message']).to eq(I18n.t('notes.create.success'))
                end
            end

            context 'with invalid parameters' do
                context 'when a required parameter is missing' do
                    before { post :create, params: {} }

                    let(:missing_parameter) { 'note' }
                    it_behaves_like 'bad request when a parameter is missing'
                end

                context 'when the title is blank' do
                    before do
                        note_params[:title] = ''
                        post :create, params: { note: note_params }
                    end

                    let(:message) { "La validación falló: Título no puede estar en blanco" }
                    it_behaves_like 'unprocessable entity with message'

                    it 'returns detail with errors' do
                        expect(response_body['errors'].first['meta']['title']).to be_present
                    end
                end

                context 'when the content is too long' do
                    before do
                        limit = user.utility.review_max_words
                        note_params[:content] = 'word ' * (limit + 1)
                        post :create, params: { note: note_params }
                    end

                    let(:message) do
                        limit = user.utility.review_max_words
                        utility_name = user.utility.name
                        "La validación falló: Contenido demasiado largo (máximo #{limit} palabras para #{utility_name})"
                    end
                    it_behaves_like 'unprocessable entity with message'
                end
            end
        end

        context 'when there is no user logged in' do
            before { post :create, params: { note: note_params } }

            it_behaves_like 'unauthorized'
        end
    end
end