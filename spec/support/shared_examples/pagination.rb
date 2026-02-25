RSpec.shared_examples 'a paginated response' do |current_page, total_pages, total_count|
    it 'responds with the expected pagination metadata' do
        expected_meta = {
            'current_page' => current_page,
            'next_page' => (current_page < total_pages ? current_page + 1 : nil),
            'prev_page' => (current_page > 1 ? current_page - 1 : nil),
            'total_pages' => total_pages,
            'total_count' => total_count
        }

        expect(response_body['meta']).to eq(expected_meta)
    end
end