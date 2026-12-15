package com.premiernuts.identity.features.user.dto;

import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
public class UpdateUserDTO {

    private String username;
    private String fullName;
    private String email;
    private String phone;
    private Long departmentId;
    private Long managerId;
    private String avatarUrl;
    private String jobTitle;
    private String teamName;
    private String employmentType;
    private String responsibilities;
    private String coordination;
    private Long roleId;
    private List<Long> roleIds;
    private List<Long> permissionIds;
}
