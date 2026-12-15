package com.premiernuts.identity.features.company.service.impl;

import com.premiernuts.identity.core.enums.EStatus;
import com.premiernuts.identity.core.exception.ErrorCodes;
import com.premiernuts.identity.core.exception.PnException;
import com.premiernuts.identity.core.security.UserContext;
import com.premiernuts.identity.core.security.UserPrincipal;
import com.premiernuts.identity.features.company.dto.CompanyDTO;
import com.premiernuts.identity.features.company.dto.CompanyResourceDTO;
import com.premiernuts.identity.features.company.dto.DepartmentDTO;
import com.premiernuts.identity.features.company.dto.OrgMemberDTO;
import com.premiernuts.identity.features.company.dto.UpdateCompanyDTO;
import com.premiernuts.identity.features.company.mapper.CompanyMapper;
import com.premiernuts.identity.features.company.service.CompanyService;
import com.premiernuts.identity.features.company.validator.CompanyValidator;
import com.premiernuts.identity.jpa.domain.company.Company;
import com.premiernuts.identity.jpa.domain.company.CompanyResource;
import com.premiernuts.identity.jpa.domain.company.Department;
import com.premiernuts.identity.jpa.domain.role.Role;
import com.premiernuts.identity.jpa.domain.user.User;
import com.premiernuts.identity.jpa.repository.company.CompanyRepository;
import com.premiernuts.identity.jpa.repository.company.CompanyResourceRepository;
import com.premiernuts.identity.jpa.repository.company.DepartmentRepository;
import com.premiernuts.identity.jpa.repository.role.RoleRepository;
import com.premiernuts.identity.jpa.repository.user.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@Slf4j
@Service
@RequiredArgsConstructor
public class CompanyServiceImpl implements CompanyService {

    private static final String EMPLOYMENT_TYPE_SYSTEM = "SYSTEM";

    private final CompanyRepository companyRepository;
    private final DepartmentRepository departmentRepository;
    private final CompanyResourceRepository companyResourceRepository;
    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final CompanyMapper companyMapper;
    private final CompanyValidator companyValidator;

    @Override
    @Transactional(readOnly = true)
    public CompanyDTO getCompanyById(Long id) {
        Optional<Company> companyOpt = companyRepository.findById(id);
        if (companyOpt.isEmpty()) {
            throw new PnException(ErrorCodes.COMMON.NOT_FOUND);
        }
        return companyMapper.toDTO(companyOpt.get());
    }

    @Override
    @Transactional
    public CompanyDTO updateCompany(Long id, UpdateCompanyDTO request) {
        UserPrincipal principal = UserContext.get();
        companyValidator.validateUpdateCompany(principal, request);

        Optional<Company> companyOpt = companyRepository.findById(id);
        if (companyOpt.isEmpty()) {
            throw new PnException(ErrorCodes.COMMON.NOT_FOUND);
        }
        Company company = companyOpt.get();

        companyMapper.updateEntity(company, request);
        company = companyRepository.save(company);
        return companyMapper.toDTO(company);
    }

    @Override
    @Transactional(readOnly = true)
    public List<DepartmentDTO> getDepartments(Long companyId) {
        List<Department> list;
        if (companyId != null) {
            list = departmentRepository.findAllByCompanyIdAndStatusOrderByIdAsc(companyId, EStatus.ACTIVE.name());
        } else {
            list = departmentRepository.findAllByStatusOrderByIdAsc(EStatus.ACTIVE.name());
        }

        List<DepartmentDTO> dtos = new ArrayList<>();
        for (Department d : list) {
            dtos.add(companyMapper.toDepartmentDTO(d));
        }
        return dtos;
    }

    @Override
    @Transactional(readOnly = true)
    public List<CompanyResourceDTO> getCompanyResources(Long companyId) {
        List<CompanyResource> resources = companyResourceRepository
                .findAllByCompanyIdAndStatusOrderByDisplayOrderAscIdAsc(companyId, EStatus.ACTIVE.name());

        List<Department> departments = departmentRepository.findAllByCompanyId(companyId);
        Map<Long, Department> deptMap = new HashMap<>();
        for (Department d : departments) {
            deptMap.put(d.getId(), d);
        }

        List<CompanyResourceDTO> dtos = new ArrayList<>();
        for (CompanyResource res : resources) {
            Department dept = null;
            if (res.getDepartmentId() != null) {
                dept = deptMap.get(res.getDepartmentId());
            }
            dtos.add(companyMapper.toResourceDTO(res, dept));
        }
        return dtos;
    }

    @Override
    @Transactional(readOnly = true)
    public List<OrgMemberDTO> getOrgChart(Long companyId) {
        List<User> activeUsers = userRepository.findAllByCompanyIdAndStatusOrderByIdAsc(companyId, EStatus.ACTIVE.name());
        List<Department> departments = departmentRepository.findAllByCompanyId(companyId);
        List<Role> roles = roleRepository.findAll();

        Map<Long, Department> deptMap = new HashMap<>();
        for (Department d : departments) {
            deptMap.put(d.getId(), d);
        }

        Map<Long, Role> roleMap = new HashMap<>();
        for (Role r : roles) {
            roleMap.put(r.getId(), r);
        }

        Map<Long, String> userNameMap = new HashMap<>();
        for (User u : activeUsers) {
            userNameMap.put(u.getId(), u.getFullName());
        }

        List<OrgMemberDTO> result = new ArrayList<>();
        for (User u : activeUsers) {
            if (EMPLOYMENT_TYPE_SYSTEM.equalsIgnoreCase(u.getEmploymentType())) {
                continue;
            }
            Department dept = null;
            if (u.getDepartmentId() != null) {
                dept = deptMap.get(u.getDepartmentId());
            }
            Role role = null;
            if (u.getRoleId() != null) {
                role = roleMap.get(u.getRoleId());
            }
            String managerName = null;
            if (u.getManagerId() != null) {
                managerName = userNameMap.get(u.getManagerId());
            }
            result.add(companyMapper.toOrgMemberDTO(u, dept, role, managerName));
        }
        return result;
    }
}
