package com.premiernuts.identity.features.company.dto;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class CompanyResourceDTO {

    private Long id;
    private Long companyId;
    private Long departmentId;
    private String departmentCode;
    private String departmentName;
    private String category;
    private String code;
    private String name;
    private String description;
    private String ownerName;
    private String url;
    private String note;
    private Integer displayOrder;
    private String status;
}
