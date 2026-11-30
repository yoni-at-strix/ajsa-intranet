package org.ajsa.cdtr.dao;

import java.util.Calendar;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class TravelDao {

    private static final String SELECT =
            "SELECT t.*, p.uid, p.full_name, p.rank_title, p.unit, p.service_number, p.manager_uid "
          + "FROM travel_notifications t JOIN personnel p ON p.id = t.personnel_id ";

    @Autowired
    private JdbcTemplate jdbc;

    public List<Map<String, Object>> forPersonnel(int personnelId) {
        return jdbc.queryForList(SELECT + "WHERE t.personnel_id = ? ORDER BY t.depart_on DESC", personnelId);
    }

    public Map<String, Object> findById(int id) {
        List<Map<String, Object>> rows = jdbc.queryForList(SELECT + "WHERE t.id = ?", id);
        return rows.isEmpty() ? null : rows.get(0);
    }

    public List<Map<String, Object>> pendingForManager(String managerUid) {
        return jdbc.queryForList(SELECT + "WHERE t.status = 'PENDING' AND p.manager_uid = ? ORDER BY t.depart_on", managerUid);
    }

    public List<Map<String, Object>> pendingAll() {
        return jdbc.queryForList(SELECT + "WHERE t.status = 'PENDING' ORDER BY t.depart_on");
    }

    public List<Map<String, Object>> recentDecisions() {
        return jdbc.queryForList(SELECT + "WHERE t.status <> 'PENDING' ORDER BY t.decided_at DESC LIMIT 15");
    }

    public synchronized String nextRef() {
        int year = Calendar.getInstance().get(Calendar.YEAR);
        String prefix = "TN-" + year + "-";
        List<String> last = jdbc.queryForList(
                "SELECT ref FROM travel_notifications WHERE ref LIKE ? ORDER BY id DESC LIMIT 1", String.class, prefix + "%");
        int n = 1;
        if (!last.isEmpty()) {
            n = Integer.parseInt(last.get(0).substring(prefix.length())) + 1;
        }
        return prefix + String.format("%04d", n);
    }

    public int insert(String ref, int personnelId, String country, String city, String departOn, String returnOn,
                      String travelType, String purpose, String contacts, String attachmentName, String attachmentPath) {
        jdbc.update("INSERT INTO travel_notifications (ref, personnel_id, destination_country, destination_city, depart_on, "
                  + "return_on, travel_type, purpose, foreign_contacts, attachment_name, attachment_path, status, submitted_at) "
                  + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'PENDING', NOW())",
                ref, personnelId, country, city, departOn, returnOn, travelType, purpose, contacts, attachmentName, attachmentPath);
        return jdbc.queryForObject("SELECT id FROM travel_notifications WHERE ref = ?", Integer.class, ref);
    }

    public void decide(int id, String status, String actor, String comment) {
        jdbc.update("UPDATE travel_notifications SET status = ?, decided_by = ?, decided_at = NOW(), decision_comment = ? WHERE id = ?",
                status, actor, comment, id);
    }
}
