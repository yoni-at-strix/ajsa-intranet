package org.ajsa.cdtr.model;

import java.io.Serializable;
import java.util.HashSet;
import java.util.Set;

/** The signed-in member of staff, held in the HTTP session. */
public class SessionUser implements Serializable {

    private static final long serialVersionUID = 1L;

    private String uid;
    private String dn;
    private String fullName;
    private String title;
    private String unit;
    private Integer personnelId;
    private Set<String> groups = new HashSet<String>();

    public boolean isManager() {
        return groups.contains("managers");
    }

    public boolean isVetting() {
        return groups.contains("vetting-officers") || groups.contains("admins");
    }

    public String getUid() { return uid; }
    public void setUid(String uid) { this.uid = uid; }
    public String getDn() { return dn; }
    public void setDn(String dn) { this.dn = dn; }
    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getUnit() { return unit; }
    public void setUnit(String unit) { this.unit = unit; }
    public Integer getPersonnelId() { return personnelId; }
    public void setPersonnelId(Integer personnelId) { this.personnelId = personnelId; }
    public Set<String> getGroups() { return groups; }
    public void setGroups(Set<String> groups) { this.groups = groups; }
}
