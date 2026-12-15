package com.premiernuts.identity.features.company.dto;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class OrgMemberDTO {

    private Long id;
    private String username;
    private String fullName;
    private String email;
    private String phone;
    private Long departmentId;
    private String departmentCode;
    private String departmentName;
    private Long roleId;
    private String roleCode;
    private String roleName;
    private Integer roleLevel;
    private Long managerId;
    private String managerName;
    private String jobTitle;
    private String teamName;
    private String employmentType;
    private String responsibilities;
    private String coordination;
    private String status;
}
