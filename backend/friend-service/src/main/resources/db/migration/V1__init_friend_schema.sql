CREATE TABLE friend_requests (
    id CHAR(36) NOT NULL PRIMARY KEY,
    sender_id CHAR(36) NOT NULL,
    receiver_id CHAR(36) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    message VARCHAR(500),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uk_friend_request_pair UNIQUE (sender_id, receiver_id)
);

CREATE INDEX idx_friend_requests_receiver ON friend_requests(receiver_id, status);

CREATE TABLE friend_relationships (
    id CHAR(36) NOT NULL PRIMARY KEY,
    user_id CHAR(36) NOT NULL,
    friend_user_id CHAR(36) NOT NULL,
    friend_display_name VARCHAR(100) NOT NULL,
    friend_email VARCHAR(255),
    friend_avatar_url VARCHAR(500),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_friend_relationship UNIQUE (user_id, friend_user_id)
);

CREATE INDEX idx_friend_relationships_user ON friend_relationships(user_id);
CREATE INDEX idx_friend_relationships_search ON friend_relationships(user_id, friend_display_name);
