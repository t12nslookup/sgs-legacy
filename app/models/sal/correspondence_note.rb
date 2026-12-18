# == Schema Information
#
# Table name: sal.correspondence_note
#
#  attn_for            :string(2000)
#  correspondence_date :datetime
#  created_date        :datetime         not null
#  creator             :string(240)      not null
#  current_state       :decimal(38, )
#  due_date            :datetime
#  note                :string(4000)     not null
#  pinned              :decimal(38, )
#  correspondence_id   :decimal(38, )    not null, indexed
#  note_id             :decimal(38, )    not null, primary key
#
# Indexes
#
#  index_correspondence_note_on_correspondence_id  (correspondence_id)
#
module Sal
  class CorrespondenceNote < SourceRecord
    self.table_name = "sal.correspondence_note"
    self.primary_key = "note_id"

    # Notes on a job issue plus its state changes that carry a reason, newest first as on the original job page.
    def self.for_job_issue(issue_id)
      connection.select_all(sanitize_sql([ <<~SQL.squish, { issue: issue_id } ])).map { |row| JobNote.new(**row.symbolize_keys) }
        SELECT * FROM (
          SELECT c.correspondence_id, n.note_id, c.updated_at AS first_date,
                 COALESCE(st.when_changed, n.created_date) AS noted_at, n.creator AS noted_by, n.note,
                 sn.state_name, sn.state_colour
            FROM sal.jobissue_to_correspondence link
            JOIN sal.correspondence c ON c.correspondence_id = link.correspondence_id
            JOIN sal.correspondence_note n ON n.correspondence_id = c.correspondence_id
            LEFT JOIN sal.correspondence_state st ON st.state_id = n.current_state
            LEFT JOIN sal.correspondence_state_names sn ON sn.state_id = st.current_state
           WHERE link.jobissue_jobissue_id = :issue AND link.expired IS NULL
          UNION ALL
          SELECT NULL, NULL, s.date_of_change, s.date_of_change, s.who_changed_it,
                 CONCAT(sn.state_name, ': ', s.reason_for_change), NULL, NULL
            FROM sal.job_state s JOIN sal.job_state_names sn ON sn.state_id = s.current_state
           WHERE s.jobissue_jobissue_id = :issue AND s.reason_for_change IS NOT NULL
        ) notes ORDER BY first_date DESC, correspondence_id, note_id
      SQL
    end

    JobNote = Struct.new(:correspondence_id, :note_id, :first_date, :noted_at, :noted_by, :note, :state_name, :state_colour,
                         keyword_init: true)

    # Notes on an attempt (excluding detached ones) with the state name and colour shown on the original quote.
    def self.for_attempt(attempt_id)
      joins("JOIN sal.attempt_to_correspondence link ON link.correspondence_id = sal.correspondence_note.correspondence_id " \
            "AND link.expired IS NULL")
        .joins("JOIN sal.correspondence c ON c.correspondence_id = sal.correspondence_note.correspondence_id")
        .joins("LEFT JOIN sal.correspondence_state st ON st.state_id = sal.correspondence_note.current_state")
        .joins("LEFT JOIN sal.correspondence_state_names sn ON sn.state_id = st.current_state")
        .where("link.attempt_attempt_id = ?", attempt_id)
        .select("sal.correspondence_note.note_id, sal.correspondence_note.creator, sal.correspondence_note.note, " \
                "COALESCE(st.when_changed, sal.correspondence_note.created_date) AS noted_at, " \
                "COALESCE(st.who_changed, sal.correspondence_note.creator) AS noted_by, " \
                "sn.state_name, sn.state_colour")
        .order("c.created_date, sal.correspondence_note.correspondence_id, sal.correspondence_note.note_id, st.when_changed")
    end
  end
end
