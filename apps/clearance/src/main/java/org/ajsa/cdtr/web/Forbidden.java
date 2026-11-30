package org.ajsa.cdtr.web;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.ResponseStatus;

@ResponseStatus(value = HttpStatus.FORBIDDEN, reason = "You are not authorised to view this record.")
public class Forbidden extends RuntimeException {
    private static final long serialVersionUID = 1L;
}
