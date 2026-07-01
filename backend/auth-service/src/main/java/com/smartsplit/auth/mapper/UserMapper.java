package com.smartsplit.auth.mapper;

import com.smartsplit.auth.dto.response.UserResponse;
import com.smartsplit.auth.dto.response.UserSearchResponse;
import com.smartsplit.auth.entity.User;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface UserMapper {

    @Mapping(target = "status", expression = "java(user.getStatus().name())")
    UserResponse toResponse(User user);

    UserSearchResponse toSearchResponse(User user);
}
