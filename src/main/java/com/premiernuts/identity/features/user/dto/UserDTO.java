package com.premiernuts.identity.features.user.dto;

import lombok.Getter;
import lombok.Setter;

import java.time.Instant;
import java.util.List;

@Getter
@Setter
public class UserDTO {

    private Long id;
    private Long companyId;
    private Long departmentId;
    private String departmentName;
    private Long managerId;
    private String managerName;
    private String username;
    private String fullName;
    private String email;
    private String phone;
    private String avatarUrl;
    private String jobTitle;
    private String teamName;
    private String employmentType;
    private String responsibilities;
    private String coordination;
    private String status;
    private Instant lastLoginAt;
    private Instant createdAt;
    private Instant updatedAt;
    private Long roleId;
    private String roleCode;
    private String roleName;
    private Integer roleLevel;
    private Boolean canManage;
    private List<String> roles;
    private List<Long> roleIds;
    private List<Long> permissionIds;
    private List<String> permissions;
}
