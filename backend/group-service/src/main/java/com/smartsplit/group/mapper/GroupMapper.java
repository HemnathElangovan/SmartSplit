package com.smartsplit.group.mapper;

import com.smartsplit.group.dto.response.GroupDetailResponse;
import com.smartsplit.group.dto.response.GroupInvitationResponse;
import com.smartsplit.group.dto.response.GroupMemberResponse;
import com.smartsplit.group.dto.response.GroupResponse;
import com.smartsplit.group.entity.Group;
import com.smartsplit.group.entity.GroupInvitation;
import com.smartsplit.group.entity.GroupMember;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface GroupMapper {

    @Mapping(target = "memberCount", ignore = true)
    @Mapping(target = "myRole", ignore = true)
    GroupResponse toGroupResponse(Group group);

    @Mapping(target = "memberCount", ignore = true)
    @Mapping(target = "myRole", ignore = true)
    @Mapping(target = "members", ignore = true)
    GroupDetailResponse toGroupDetailResponse(Group group);

    @Mapping(target = "role", expression = "java(member.getRole().name())")
    GroupMemberResponse toMemberResponse(GroupMember member);

    @Mapping(target = "status", expression = "java(invitation.getStatus().name())")
    @Mapping(target = "groupName", ignore = true)
    GroupInvitationResponse toInvitationResponse(GroupInvitation invitation);
}
