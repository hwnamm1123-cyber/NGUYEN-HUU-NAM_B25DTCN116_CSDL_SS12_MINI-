create database social_network;
use social_network;

-- Bảng Người dùng
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Bảng Bài viết (Có hỗ trợ xóa mềm)
CREATE TABLE posts (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE -- tự đôngj xóa bảng con 
);

-- Bảng Lượt thích
CREATE TABLE likes (
    like_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE
);

-- Bảng Bình luận
CREATE TABLE comments (
    comment_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE
);

-- Bảng Bạn bè
CREATE TABLE friends (
    user_id1 INT NOT NULL,
    user_id2 INT NOT NULL,
    status ENUM('pending', 'accepted') DEFAULT 'pending',
    PRIMARY KEY (user_id1, user_id2),
    FOREIGN KEY (user_id1) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id2) REFERENCES users(user_id) ON DELETE CASCADE
);

create index idx_posts_created_at on posts(created_at);

-- taoj view an toan 
create view view_user_info as 
select user_id, username, email, created_at
from users;

-- mở rộng thống kê 
create view view_post_statistics as 
select 	
	p.post_id,
    p.content,
    u.username as author,
    count(distinct l.like_id) as total_likes,
    count(distinct c.comment_id) as total_comments
from posts p
join users u on p.user_id = u.user_id
left join likes l on p.post_id = l.post_id
where p.is_deleted = flase
group by p.post_id;

-- đăng ký tai khoan
delimiter //
create procedure sp_add_user(
	in p_username varchar(50),
    in p_password varchar(255),
    in p_email varchar(100)
)
begin 
	if exists (select 1 from users where email = p_email) then 
		signal sqlstate '45000' set MESSAGE_TEXT = 'email đã sử dụng';
	else 
		insert into users (username, password, email) values (p_username, p_password, p_email);
	end if;
end //
delimiter ;

-- đăng bài viết điều hướng 
delimiter //
create procedure sp_create_post( 
	in p_user_id int,
    in p_content text,
    out p_new_post_id int
)
begin 
	insert into posts (user_id, content) values (p_user_id, p_content);
    set p_new_post_id = LAST_INSERT_ID();
end //
delimiter ;

-- bạn bè phân trang 
delimiter //
create procedure sp_get_friends(
	in p_user_id int,
    in p_limit int,
    in p_offset int 
)
begin 
	select u.user_id, u.username, u.email 
    from users u
    join friends f on (u.user_id = f.user_id1 OR u.user_id = f.user_id2)
    where (f.user_id1 = p_user_id OR f.user_id2 = p_user_id)
		and f.status = 'accepted'
        and u.user_id <> p_user_id
        limit p_limit offset p_offset;
    end // 
    delimiter ;
    
    -- kịch bản mẫu 
    -- Thêm người dùng
INSERT INTO users (username, password, email) VALUES 
('nam_nguyen', 'hash_pass_1', 'nam@gmail.com'),
('rikkei_dev', 'hash_pass_2', 'dev@rikkei.com'),
('social_admin', 'hash_pass_3', 'admin@social.com');

-- Đăng bài viết
INSERT INTO posts (user_id, content) VALUES 
(1, 'Chào mừng đến với dự án Social Network!'),
(2, 'Học MySQL rất thú vị.'),
(3, 'Đây là bài viết của admin.');

-- Tương tác
INSERT INTO likes (user_id, post_id) VALUES (2, 1), (3, 1), (1, 2);
INSERT INTO comments (user_id, post_id, content) VALUES (2, 1, 'Dự án hay quá!'), (1, 2, 'Đúng vậy.');

-- Kết bạn
INSERT INTO friends (user_id1, user_id2, status) VALUES (1, 2, 'accepted'), (1, 3, 'accepted');
    