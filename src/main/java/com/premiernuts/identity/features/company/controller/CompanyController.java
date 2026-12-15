package com.premiernuts.identity.features.company.controller;

import com.premiernuts.identity.core.aop.LogActivity;
import com.premiernuts.identity.core.constants.CommonConstants;
import com.premiernuts.identity.core.dto.ResponseData;
import com.premiernuts.identity.core.enums.EPermission;
import com.premiernuts.identity.core.security.UserContext;
import com.premiernuts.identity.core.security.UserPrincipal;
import com.premiernuts.identity.core.utils.ResponseUtils;
import com.premiernuts.identity.features.company.constants.CompanyEndpoints;
import com.premiernuts.identity.features.company.dto.CompanyDTO;
import com.premiernuts.identity.features.company.dto.CompanyResourceDTO;
import com.premiernuts.identity.features.company.dto.DepartmentDTO;
import com.premiernuts.identity.features.company.dto.OrgMemberDTO;
import com.premiernuts.identity.features.company.dto.UpdateCompanyDTO;
import com.premiernuts.identity.features.company.service.CompanyService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@Slf4j
@RestController
@RequestMapping(CompanyEndpoints.BASE)
@RequiredArgsConstructor
public class CompanyController {

    private final CompanyService companyService;

    @GetMapping(CompanyEndpoints.COMPANY)
    @LogActivity(requireAuth = true)
    public ResponseEntity<ResponseData<CompanyDTO>> getMyCompany() {
        Long companyId = resolveCompanyId();
        CompanyDTO company = companyService.getCompanyById(companyId);
        return ResponseUtils.toSuccess(company);
    }

    @PutMapping(CompanyEndpoints.COMPANY)
    @LogActivity(requireAuth = true, permissions = {EPermission.Names.COMPANY_MANAGE})
    public ResponseEntity<ResponseData<CompanyDTO>> updateCompany(@RequestBody UpdateCompanyDTO request) {
        Long companyId = resolveCompanyId();
        CompanyDTO updated = companyService.updateCompany(companyId, request);
        return ResponseUtils.toSuccess(updated);
    }

    @GetMapping(CompanyEndpoints.DEPARTMENTS)
    @LogActivity(requireAuth = true)
    public ResponseEntity<ResponseData<List<DepartmentDTO>>> getDepartments() {
        UserPrincipal principal = UserContext.get();
        Long companyId = null;
        if (principal != null) {
            companyId = principal.getCompanyId();
        }

        List<DepartmentDTO> list = companyService.getDepartments(companyId);
        return ResponseUtils.toSuccess(list);
    }

    @GetMapping(CompanyEndpoints.COMPANY_RESOURCES)
    @LogActivity(requireAuth = true)
    public ResponseEntity<ResponseData<List<CompanyResourceDTO>>> getCompanyResources() {
        Long companyId = resolveCompanyId();
        List<CompanyResourceDTO> list = companyService.getCompanyResources(companyId);
        return ResponseUtils.toSuccess(list);
    }

    @GetMapping(CompanyEndpoints.COMPANY_ORG_CHART)
    @LogActivity(requireAuth = true)
    public ResponseEntity<ResponseData<List<OrgMemberDTO>>> getOrgChart() {
        Long companyId = resolveCompanyId();
        List<OrgMemberDTO> list = companyService.getOrgChart(companyId);
        return ResponseUtils.toSuccess(list);
    }

    private Long resolveCompanyId() {
        UserPrincipal principal = UserContext.get();
        if (principal != null && principal.getCompanyId() != null) {
            return principal.getCompanyId();
        }
        return CommonConstants.DEFAULT_COMPANY_ID;
    }
}
