package com.premiernuts.identity.features.company.mapper;

import com.premiernuts.identity.core.utils.StringHelper;
import com.premiernuts.identity.features.company.dto.CompanyDTO;
import com.premiernuts.identity.features.company.dto.CompanyResourceDTO;
import com.premiernuts.identity.features.company.dto.DepartmentDTO;
import com.premiernuts.identity.features.company.dto.OrgMemberDTO;
import com.premiernuts.identity.features.company.dto.UpdateCompanyDTO;
import com.premiernuts.identity.jpa.domain.company.Company;
import com.premiernuts.identity.jpa.domain.company.CompanyResource;
import com.premiernuts.identity.jpa.domain.company.Department;
import com.premiernuts.identity.jpa.domain.role.Role;
import com.premiernuts.identity.jpa.domain.user.User;
import org.springframework.stereotype.Component;

@Component
public class CompanyMapper {

    public CompanyDTO toDTO(Company entity) {
        if (entity == null) {
            return null;
        }

        CompanyDTO dto = new CompanyDTO();
        dto.setId(entity.getId());
        dto.setCode(entity.getCode());
        dto.setName(entity.getName());
        dto.setSlogan(entity.getSlogan());
        dto.setBranchName(entity.getBranchName());
        dto.setTaxCode(entity.getTaxCode());
        dto.setAddress(entity.getAddress());
        dto.setPhone(entity.getPhone());
        dto.setEmail(entity.getEmail());
        dto.setWebsite(entity.getWebsite());
        dto.setDescription(entity.getDescription());
        dto.setVision(entity.getVision());
        dto.setMission(entity.getMission());
        dto.setCoreValues(entity.getCoreValues());
        dto.setStatus(entity.getStatus());
        return dto;
    }

    public DepartmentDTO toDepartmentDTO(Department entity) {
        if (entity == null) {
            return null;
        }

        DepartmentDTO dto = new DepartmentDTO();
        dto.setId(entity.getId());
        dto.setCompanyId(entity.getCompanyId());
        dto.setCode(entity.getCode());
        dto.setName(entity.getName());
        dto.setDescription(entity.getDescription());
        dto.setStatus(entity.getStatus());
        return dto;
    }

    public CompanyResourceDTO toResourceDTO(CompanyResource entity, Department department) {
        if (entity == null) {
            return null;
        }

        CompanyResourceDTO dto = new CompanyResourceDTO();
        dto.setId(entity.getId());
        dto.setCompanyId(entity.getCompanyId());
        dto.setDepartmentId(entity.getDepartmentId());
        if (department != null) {
            dto.setDepartmentCode(department.getCode());
            dto.setDepartmentName(department.getName());
        }
        dto.setCategory(entity.getCategory());
        dto.setCode(entity.getCode());
        dto.setName(entity.getName());
        dto.setDescription(entity.getDescription());
        dto.setOwnerName(entity.getOwnerName());
        dto.setUrl(entity.getUrl());
        dto.setNote(entity.getNote());
        dto.setDisplayOrder(entity.getDisplayOrder());
        dto.setStatus(entity.getStatus());
        return dto;
    }

    public OrgMemberDTO toOrgMemberDTO(User user, Department department, Role role, String managerName) {
        if (user == null) {
            return null;
        }

        OrgMemberDTO dto = new OrgMemberDTO();
        dto.setId(user.getId());
        dto.setUsername(user.getUsername());
        dto.setFullName(user.getFullName());
        dto.setEmail(user.getEmail());
        dto.setPhone(user.getPhone());
        dto.setDepartmentId(user.getDepartmentId());
        if (department != null) {
            dto.setDepartmentCode(department.getCode());
            dto.setDepartmentName(department.getName());
        }
        dto.setRoleId(user.getRoleId());
        if (role != null) {
            dto.setRoleCode(role.getCode());
            dto.setRoleName(role.getName());
            dto.setRoleLevel(role.getLevel());
        }
        dto.setManagerId(user.getManagerId());
        dto.setManagerName(managerName);
        dto.setJobTitle(user.getJobTitle());
        dto.setTeamName(user.getTeamName());
        dto.setEmploymentType(user.getEmploymentType());
        dto.setResponsibilities(user.getResponsibilities());
        dto.setCoordination(user.getCoordination());
        dto.setStatus(user.getStatus());
        return dto;
    }

    public void updateEntity(Company company, UpdateCompanyDTO request) {
        if (company == null || request == null) {
            return;
        }

        if (StringHelper.isNotBlank(request.getName())) {
            company.setName(StringHelper.trim(request.getName()));
        }
        if (request.getSlogan() != null) {
            company.setSlogan(StringHelper.trim(request.getSlogan()));
        }
        if (request.getBranchName() != null) {
            company.setBranchName(StringHelper.trim(request.getBranchName()));
        }
        if (request.getTaxCode() != null) {
            company.setTaxCode(StringHelper.trim(request.getTaxCode()));
        }
        if (request.getEmail() != null) {
            company.setEmail(StringHelper.trim(request.getEmail()));
        }
        if (request.getPhone() != null) {
            company.setPhone(StringHelper.trim(request.getPhone()));
        }
        if (request.getAddress() != null) {
            company.setAddress(StringHelper.trim(request.getAddress()));
        }
        if (request.getWebsite() != null) {
            company.setWebsite(StringHelper.trim(request.getWebsite()));
        }
        if (request.getDescription() != null) {
            company.setDescription(StringHelper.trim(request.getDescription()));
        }
        if (request.getVision() != null) {
            company.setVision(StringHelper.trim(request.getVision()));
        }
        if (request.getMission() != null) {
            company.setMission(StringHelper.trim(request.getMission()));
        }
        if (request.getCoreValues() != null) {
            company.setCoreValues(StringHelper.trim(request.getCoreValues()));
        }
    }
}
