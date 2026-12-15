package com.premiernuts.identity.features.user.mapper;

import com.premiernuts.identity.core.constants.CommonConstants;
import com.premiernuts.identity.core.enums.EStatus;
import com.premiernuts.identity.core.utils.PasswordHelper;
import com.premiernuts.identity.core.utils.StringHelper;
import com.premiernuts.identity.features.user.dto.CreateUserDTO;
import com.premiernuts.identity.features.user.dto.UpdateUserDTO;
import com.premiernuts.identity.features.user.dto.UserDTO;
import com.premiernuts.identity.features.user.dto.UserDetailContext;
import com.premiernuts.identity.jpa.domain.user.User;
import org.springframework.stereotype.Component;

@Component
public class UserMapper {

    private static final String DEFAULT_EMPLOYMENT_TYPE = "FULL_TIME";

    public UserDTO toDTO(User user, UserDetailContext context) {
        if (user == null) {
            return null;
        }

        UserDTO dto = new UserDTO();
        dto.setId(user.getId());
        dto.setCompanyId(user.getCompanyId());
        dto.setDepartmentId(user.getDepartmentId());
        dto.setManagerId(user.getManagerId());
        dto.setUsername(user.getUsername());
        dto.setFullName(user.getFullName());
        dto.setEmail(user.getEmail());
        dto.setPhone(user.getPhone());
        dto.setAvatarUrl(user.getAvatarUrl());
        dto.setJobTitle(user.getJobTitle());
        dto.setTeamName(user.getTeamName());
        dto.setEmploymentType(user.getEmploymentType());
        dto.setResponsibilities(user.getResponsibilities());
        dto.setCoordination(user.getCoordination());
        dto.setStatus(user.getStatus());
        dto.setLastLoginAt(user.getLastLoginAt());
        dto.setCreatedAt(user.getCreatedAt());
        dto.setUpdatedAt(user.getUpdatedAt());

        if (context != null) {
            dto.setDepartmentName(context.getDepartmentName());
            dto.setManagerName(context.getManagerName());
            dto.setRoleId(context.getPrimaryRoleId());
            dto.setRoleCode(context.getPrimaryRoleCode());
            dto.setRoleName(context.getPrimaryRoleName());
            dto.setRoles(context.getRoleCodes());
            dto.setRoleIds(context.getRoleIds());
            dto.setPermissionIds(context.getPermissionIds());
            dto.setPermissions(context.getPermissionCodes());
        }
        return dto;
    }

    public User toEntity(CreateUserDTO request, Long defaultCompanyId) {
        if (request == null) {
            return null;
        }

        Long companyId = defaultCompanyId;
        if (request.getCompanyId() != null) {
            companyId = request.getCompanyId();
        }
        if (companyId == null) {
            companyId = CommonConstants.DEFAULT_COMPANY_ID;
        }

        User user = new User();
        user.setCompanyId(companyId);
        user.setDepartmentId(request.getDepartmentId());
        user.setManagerId(request.getManagerId());

        Long roleId = request.getRoleId();
        if (roleId == null && request.getRoleIds() != null && !request.getRoleIds().isEmpty()) {
            roleId = request.getRoleIds().get(0);
        }
        user.setRoleId(roleId);

        user.setUsername(StringHelper.toLowerCase(request.getUsername()));
        user.setPasswordHash(PasswordHelper.hash(request.getPassword()));
        user.setFullName(StringHelper.trim(request.getFullName()));
        if (StringHelper.isNotBlank(request.getEmail())) {
            user.setEmail(StringHelper.toLowerCase(request.getEmail()));
        }
        if (StringHelper.isNotBlank(request.getPhone())) {
            user.setPhone(StringHelper.trim(request.getPhone()));
        }
        if (StringHelper.isNotBlank(request.getJobTitle())) {
            user.setJobTitle(StringHelper.trim(request.getJobTitle()));
        }
        if (StringHelper.isNotBlank(request.getTeamName())) {
            user.setTeamName(StringHelper.trim(request.getTeamName()));
        }
        if (StringHelper.isNotBlank(request.getEmploymentType())) {
            user.setEmploymentType(StringHelper.toUpperCase(request.getEmploymentType()));
        } else {
            user.setEmploymentType(DEFAULT_EMPLOYMENT_TYPE);
        }
        if (StringHelper.isNotBlank(request.getResponsibilities())) {
            user.setResponsibilities(StringHelper.trim(request.getResponsibilities()));
        }
        if (StringHelper.isNotBlank(request.getCoordination())) {
            user.setCoordination(StringHelper.trim(request.getCoordination()));
        }
        user.setStatus(EStatus.ACTIVE.name());
        return user;
    }

    public void updateEntity(User user, UpdateUserDTO request) {
        if (user == null || request == null) {
            return;
        }

        user.setFullName(StringHelper.trim(request.getFullName()));
        if (StringHelper.isNotBlank(request.getPhone())) {
            user.setPhone(StringHelper.trim(request.getPhone()));
        }
        user.setDepartmentId(request.getDepartmentId());
        if (request.getManagerId() != null) {
            if (!request.getManagerId().equals(user.getId())) {
                user.setManagerId(request.getManagerId());
            }
        } else {
            user.setManagerId(null);
        }

        if (request.getRoleId() != null) {
            user.setRoleId(request.getRoleId());
        } else if (request.getRoleIds() != null && !request.getRoleIds().isEmpty()) {
            user.setRoleId(request.getRoleIds().get(0));
        }

        if (request.getAvatarUrl() != null) {
            user.setAvatarUrl(request.getAvatarUrl());
        }
        if (request.getJobTitle() != null) {
            user.setJobTitle(StringHelper.trimToNull(request.getJobTitle()));
        }
        if (request.getTeamName() != null) {
            user.setTeamName(StringHelper.trimToNull(request.getTeamName()));
        }
        if (StringHelper.isNotBlank(request.getEmploymentType())) {
            user.setEmploymentType(StringHelper.toUpperCase(request.getEmploymentType()));
        }
        if (request.getResponsibilities() != null) {
            user.setResponsibilities(StringHelper.trimToNull(request.getResponsibilities()));
        }
        if (request.getCoordination() != null) {
            user.setCoordination(StringHelper.trimToNull(request.getCoordination()));
        }
    }
}
