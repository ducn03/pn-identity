package com.premiernuts.identity.core.dto;

import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
@JsonInclude(JsonInclude.Include.NON_NULL)
public class ResponseData<T> {

    private Meta meta;
    private T data;

    public ResponseData() {
    }

    public ResponseData(Meta meta, T data) {
        this.meta = meta;
        this.data = data;
    }
}
