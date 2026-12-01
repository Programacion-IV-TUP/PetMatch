class CreateStatesAndLinkToCities < ActiveRecord::Migration[8.1]
  def up
    create_table :states do |t|
      t.string :name, null: false

      t.timestamps
    end
    add_index :states, :name, unique: true

    add_reference :cities, :state, foreign_key: true, null: true

    # Backfill states from existing cities.state string values
    migration_state = Class.new(ActiveRecord::Base) { self.table_name = "states" }
    migration_city = Class.new(ActiveRecord::Base) { self.table_name = "cities" }

    migration_city.reset_column_information
    migration_state.reset_column_information

    migration_city.find_each do |city|
      state_name = city[:state].to_s.strip
      next if state_name.blank?

      state_record = migration_state.find_or_create_by!(name: state_name)
      city.update_columns(state_id: state_record.id)
    end

    change_column_null :cities, :state_id, false
    remove_column :cities, :state, :string
  end

  def down
    add_column :cities, :state, :string

    migration_state = Class.new(ActiveRecord::Base) { self.table_name = "states" }
    migration_city = Class.new(ActiveRecord::Base) { self.table_name = "cities" }

    migration_city.reset_column_information
    migration_state.reset_column_information

    migration_city.find_each do |city|
      state_record = migration_state.find_by(id: city.state_id)
      city.update_columns(state: state_record&.name)
    end

    remove_reference :cities, :state, foreign_key: true
    drop_table :states
  end
end

