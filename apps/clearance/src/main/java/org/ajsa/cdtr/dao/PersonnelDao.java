package org.ajsa.cdtr.dao;

import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class PersonnelDao {

    private static final String SELECT =
            "SELECT p.id, p.uid, p.service_number, p.full_name, p.rank_title, p.unit, p.nationality, p.email, "
          + "p.manager_uid, p.date_of_birth, p.passport_no, "
          + "c.id AS clearance_id, c.level, c.granted_on, c.expires_on, c.status AS clearance_status, "
          + "c.vetting_ref, c.notes, c.updated_by, c.updated_at "
          + "FROM personnel p LEFT JOIN clearances c ON c.personnel_id = p.id ";

    @Autowired
    private JdbcTemplate jdbc;

    public Map<String, Object> findByUid(String uid) {
        List<Map<String, Object>> rows = jdbc.queryForList(SELECT + "WHERE p.uid = ?", uid);
        return rows.isEmpty() ? null : rows.get(0);
    }

    public Map<String, Object> findById(int id) {
        List<Map<String, Object>> rows = jdbc.queryForList(SELECT + "WHERE p.id = ?", id);
        return rows.isEmpty() ? null : rows.get(0);
    }

    /** Register search used by the Vetting Section. All filters are optional. */
    public List<Map<String, Object>> search(String q, String unit, String level, String status, String sort) {
        StringBuilder sql = new StringBuilder(SELECT).append("WHERE 1=1");
        if (q != null && !q.isEmpty()) {
            sql.append(" AND (p.full_name LIKE '%").append(q).append("%'")
               .append(" OR p.service_number LIKE '%").append(q).append("%'")
               .append(" OR p.uid LIKE '%").append(q).append("%')");
        }
        if (unit != null && !unit.isEmpty()) {
            sql.append(" AND p.unit = '").append(unit).append("'");
        }
        if (level != null && !level.isEmpty()) {
            sql.append(" AND c.level = '").append(level).append("'");
        }
        if (status != null && !status.isEmpty()) {
            sql.append(" AND c.status = '").append(status).append("'");
        }
        sql.append(" ORDER BY ").append(sort == null || sort.isEmpty() ? "p.full_name" : sort);
        return jdbc.queryForList(sql.toString());
    }

    public List<String> units() {
        return jdbc.queryForList("SELECT DISTINCT unit FROM personnel ORDER BY unit", String.class);
    }

    public void updateClearance(int personnelId, String level, String expiresOn, String status, String notes, String actor) {
        jdbc.update("UPDATE clearances SET level = ?, expires_on = ?, status = ?, notes = ?, updated_by = ?, updated_at = NOW() "
                  + "WHERE personnel_id = ?", level, expiresOn, status, notes, actor, personnelId);
    }

    public void audit(String actor, String action, String detail) {
        jdbc.update("INSERT INTO audit_log (actor, action, detail, at) VALUES (?, ?, ?, NOW())", actor, action, detail);
    }

    public List<Map<String, Object>> recentAudit() {
        return jdbc.queryForList("SELECT * FROM audit_log ORDER BY at DESC LIMIT 25");
    }
}
