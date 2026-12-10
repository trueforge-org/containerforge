<?php
// Organizr reads the DATABASE_LOCATION constant. Its config default is false,
// and /app is read-only, so point it at the writable /config volume.
if (!defined('DATABASE_LOCATION')) {
    define('DATABASE_LOCATION', '/config/db/');
}
