package com.smartsplit.friend.mapper;

import com.smartsplit.friend.dto.response.FriendRequestResponse;
import com.smartsplit.friend.dto.response.FriendResponse;
import com.smartsplit.friend.entity.FriendRelationship;
import com.smartsplit.friend.entity.FriendRequest;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface FriendMapper {

    @Mapping(target = "friendUserId", source = "friendUserId")
    @Mapping(target = "displayName", source = "friendDisplayName")
    @Mapping(target = "email", source = "friendEmail")
    @Mapping(target = "avatarUrl", source = "friendAvatarUrl")
    @Mapping(target = "friendsSince", source = "createdAt")
    FriendResponse toFriendResponse(FriendRelationship relationship);

    @Mapping(target = "status", expression = "java(request.getStatus().name())")
    @Mapping(target = "senderDisplayName", ignore = true)
    @Mapping(target = "senderEmail", ignore = true)
    @Mapping(target = "senderAvatarUrl", ignore = true)
    FriendRequestResponse toRequestResponse(FriendRequest request);
}
