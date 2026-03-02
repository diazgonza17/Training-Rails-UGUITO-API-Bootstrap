ActiveAdmin.register Book do
  controller do
    def scoped_collection
      super.includes(user: :utility)
    end
  end

  permit_params :title, :author, :genre, :publisher, :year, :image, :user_id

  index do
    selectable_column
    id_column
    column :title
    column :author
    column :genre
    column :publisher
    column :year
    column :user
    column :utility
    column :created_at
    column :updated_at
    actions
  end

  filter :title
  filter :author
  filter :genre
  filter :publisher
  filter :year
  filter :user, as: :select, collection: User.all.map { |user| [user.email, user.id] }
  filter :utility
  filter :created_at
  filter :updated_at

  form do |f|
    f.inputs 'Detalles del Libro' do
      f.input :title, label: 'Titulo', required: true
      f.input :author, label: 'Autor', required: true
      f.input :genre, label: 'Genero', required: true
      f.input :publisher, label: 'Editorial', required: true
      f.input :year, label: 'Año', required: true
      f.input :image, label: 'URL Imagen', required: true,
        hint: 'URL de la imagen del libro'
    end
    f.inputs 'Asociaciones' do
        f.input :user, label: 'Usuario',
            as: :select,
            collection: User.all.map { |user| [user.email, user.id] },
            required: true,
            hint: 'La utility se asignará automaticamente segun el usuario seleccionado'
    end
    f.actions
  end

  show do
    attributes_table do
      row :id
      row :title
      row :author
      row :genre
      row :publisher
      row :year
      row :image do |book|
        image_tag book.image, style: 'max-width: 300px;' if book.image.present?
      end
      row :user do |book|
        book.user.email if book.user
      end
      row :utility do |book|
        book.utility.type if book.utility
      end
      row :created_at
      row :updated_at
    end
  end
end