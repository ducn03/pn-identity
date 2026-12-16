package com.premiernuts.identity.features.permission.service.impl;

import com.premiernuts.identity.features.permission.dto.PermissionDTO;
import com.premiernuts.identity.features.permission.mapper.PermissionMapper;
import com.premiernuts.identity.features.permission.service.PermissionService;
import com.premiernuts.identity.jpa.domain.role.Permission;
import com.premiernuts.identity.jpa.repository.role.PermissionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;

@Service
@RequiredArgsConstructor
public class PermissionServiceImpl implements PermissionService {

    private final PermissionRepository permissionRepository;
    private final PermissionMapper permissionMapper;

    @Override
    @Transactional(readOnly = true)
    public List<PermissionDTO> getPermissions() {
        List<Permission> list = permissionRepository.findAll();

        List<PermissionDTO> dtos = new ArrayList<>();
        for (Permission p : list) {
            dtos.add(permissionMapper.toDTO(p));
        }
        return dtos;
    }
}
