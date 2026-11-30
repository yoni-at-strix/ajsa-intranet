package org.ajsa.cdtr.ws;

import javax.xml.bind.annotation.XmlAccessType;
import javax.xml.bind.annotation.XmlAccessorType;
import javax.xml.bind.annotation.XmlType;

/** Personnel and clearance summary returned to calling systems. */
@XmlAccessorType(XmlAccessType.FIELD)
@XmlType(name = "PersonnelRecord")
public class PersonnelRecord {

    public boolean found;
    public String staffId;
    public String serviceNumber;
    public String fullName;
    public String rank;
    public String unit;
    public String nationality;
    public String email;
    public String clearanceLevel;
    public String clearanceStatus;
    public String clearanceExpires;
    public boolean clearanceValid;
}
