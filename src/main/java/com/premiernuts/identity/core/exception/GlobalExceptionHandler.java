package com.premiernuts.identity.core.exception;

import com.premiernuts.identity.core.dto.ResponseData;
import com.premiernuts.identity.core.utils.MessageHelper;
import com.premiernuts.identity.core.utils.ResponseUtils;
import com.premiernuts.identity.core.utils.StringHelper;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@Slf4j
@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(PnException.class)
    public ResponseEntity<ResponseData<Object>> handlePnException(PnException ex) {
        log.error("PnException: [code={}] {}", ex.getErrorCode(), ex.getErrorMessage());

        String code = ex.getErrorCode();
        String message = ex.getErrorMessage();
        if (StringHelper.isBlank(message)) {
            message = MessageHelper.getMessage(code);
        }

        if (code != null && code.startsWith("401")) {
            return ResponseUtils.unauthorized(code, message, ex.getErrors());
        }

        if (code != null && code.startsWith("403")) {
            return ResponseUtils.forbidden(code, message);
        }

        if ((code != null && code.startsWith("404")) || ErrorCodes.USER.USER_NOT_FOUND.equals(code)) {
            return ResponseUtils.notFound(code, message);
        }

        if (code != null && code.startsWith("500")) {
            return ResponseUtils.internalError(code, message);
        }

        return ResponseUtils.fail(code, message, ex.getErrors());
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<ResponseData<Object>> handleGeneralException(Exception ex) {
        log.error("Unhandled Exception: ", ex);
        return ResponseUtils.internalError(
                ErrorCodes.COMMON.INTERNAL_SERVER_ERROR,
                MessageHelper.getMessage(ErrorCodes.COMMON.INTERNAL_SERVER_ERROR)
        );
    }
}
