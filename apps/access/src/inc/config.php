<?php
// Site Access & Security Incident Desk - configuration
// Values come from the environment on the application host.

define('APP_NAME', 'Site Access & Security Incident Desk');
define('APP_VERSION', '2.4.1');
define('BASE_URL', '/access');

define('DB_HOST', getenv('SASID_DB_HOST'));
define('DB_NAME', getenv('SASID_DB_NAME'));
define('DB_USER', getenv('SASID_DB_USER'));
define('DB_PASS', getenv('SASID_DB_PASSWORD'));

define('LDAP_HOST', getenv('SASID_LDAP_HOST'));
define('LDAP_BASE', 'dc=ajsa,dc=int');
define('LDAP_PEOPLE', 'ou=people,' . LDAP_BASE);
define('LDAP_GROUPS', 'ou=groups,' . LDAP_BASE);
define('LDAP_BIND_DN', getenv('SASID_LDAP_BIND_DN'));
define('LDAP_BIND_PASS', getenv('SASID_LDAP_BIND_PASSWORD'));

define('UPLOAD_DIR', dirname(__DIR__) . '/uploads');
define('REGISTER_DIR', dirname(__DIR__) . '/register');

$ALLOWED_UPLOADS = array('pdf', 'jpg', 'jpeg', 'png', 'gif', 'doc', 'docx', 'xls', 'xlsx', 'txt');

$INCIDENT_CATEGORIES = array(
    'LOST_PASS'          => 'Lost or damaged pass',
    'UNESCORTED_VISITOR' => 'Unescorted visitor',
    'TAILGATING'         => 'Tailgating / gate control',
    'DOOR_ALARM'         => 'Door or perimeter alarm',
    'REMOVABLE_MEDIA'    => 'Removable media',
    'DOCUMENT_HANDLING'  => 'Document handling',
    'UNREPORTED_TRAVEL'  => 'Unreported foreign travel',
    'OTHER'              => 'Other',
);

$MARKINGS = array('AJSA UNMARKED', 'AJSA RESTRICTED', 'AJSA CONFIDENTIAL');
