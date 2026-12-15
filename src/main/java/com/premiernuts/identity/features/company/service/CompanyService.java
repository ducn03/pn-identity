package com.premiernuts.identity.features.company.service;

import com.premiernuts.identity.features.company.dto.CompanyDTO;
import com.premiernuts.identity.features.company.dto.CompanyResourceDTO;
import com.premiernuts.identity.features.company.dto.DepartmentDTO;
import com.premiernuts.identity.features.company.dto.OrgMemberDTO;
import com.premiernuts.identity.features.company.dto.UpdateCompanyDTO;

import java.util.List;

public interface CompanyService {

    CompanyDTO getCompanyById(Long id);

    CompanyDTO updateCompany(Long id, UpdateCompanyDTO request);

    List<DepartmentDTO> getDepartments(Long companyId);

    List<CompanyResourceDTO> getCompanyResources(Long companyId);

    List<OrgMemberDTO> getOrgChart(Long companyId);
}
