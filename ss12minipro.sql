create database ss12minipro;
use ss12minipro;

create table users (
    user_id int primary key auto_increment,
    username varchar(50) not null unique,
    password varchar(255) not null,
    email varchar(100) not null unique,
    created_at datetime default current_timestamp
);

create table posts (
    post_id int primary key auto_increment,
    user_id int not null,
    content text not null,
    created_at datetime default current_timestamp,
    foreign key (user_id) references users(user_id)
);

create table comments (
    comment_id int primary key auto_increment,
    post_id int not null,
    user_id int not null,
    content text not null,
    created_at datetime default current_timestamp,
	foreign key (post_id) references posts(post_id),
	foreign key (user_id) references users(user_id)
);

create table friends (
    user_id int not null,
    friend_id int not null,
    status varchar(20) not null,
    primary key (user_id, friend_id),
    check (status in ('pending', 'accepted')),
    check (user_id <> friend_id),
    foreign key (user_id) references users(user_id),
    foreign key (friend_id) references users(user_id)
);

create table likes (
    user_id int not null,
    post_id int not null,
    primary key (user_id, post_id),
    foreign key (user_id) references users(user_id),
    foreign key (post_id) references posts(post_id)
);

create index idx_post_created_at
on posts(created_at);

create view vw_userinfo 
as select user_id, username, email, created_at
from users;

create view vw_poststatistics 
as select p.post_id, p.content, u.username,
    count(distinct l.user_id) as total_likes,
    count(distinct c.comment_id) as total_comments
from posts p
join users u on u.user_id = p.user_id
left join likes l on l.post_id = p.post_id
left join comments c on c.post_id = p.post_id
group by p.post_id, p.content, u.username;

delimiter $$

create procedure sp_adduser(
    in p_username varchar(50),
    in p_password varchar(255),
    in p_email varchar(100)
)
begin
    if exists (
        select 1
        from users
        where email = p_email
    ) then
        signal sqlstate '45000'
        set message_text = 'Email da ton tai';
    else
        insert into users(username, password, email)
        values(p_username, p_password, p_email);
    end if;
end$$

create procedure sp_createpost(
    in p_user_id int,
    in p_content text,
    out p_post_id int
)
begin
    insert into posts(user_id, content)
    values(p_user_id, p_content);
    set p_post_id = last_insert_id();
end$$

create procedure sp_getfriends(
    in p_user_id int,
    in p_limit int,
    in p_offset int
)
begin

    select u.username, u.email
    from friends f
    join users u on u.user_id = f.friend_id
    where f.user_id = p_user_id
		and f.status = 'accepted'
    limit p_limit offset p_offset;

end$$

delimiter ;

insert into users(username, password, email)
values
    ('nguyenvana', '$2b$10$hashedpassword1', 'vana@example.com'),
    ('tranthib', '$2b$10$hashedpassword2', 'thib@example.com'),
    ('levanc', '$2b$10$hashedpassword3', 'vanc@example.com');

insert into posts(user_id, content)
values
    (1, 'Xin chào mọi người, mình là Nguyễn Văn A.'),
    (2, 'Hôm nay thời tiết Hà Nội rất đẹp.'),
    (3, 'Mọi người có tài liệu học MySQL không?');

insert into comments(post_id, user_id, content)
values
    (1, 2, 'Chào bạn Nguyễn Văn A, rất vui được làm quen.'),
    (1, 3, 'Bài viết đầu tiên rất hay đó.'),
    (2, 1, 'Đúng vậy, hôm nay trời khá mát mẻ.'),
    (3, 1, 'Mình có một số tài liệu, để mình gửi cho bạn nhé.'),
    (3, 2, 'Bạn có thể tham khảo thêm trên w3schools.');

insert into likes(user_id, post_id)
values
    (2, 1),
    (3, 1),
    (1, 2),
    (3, 2),
    (1, 3),
    (2, 3);

insert into friends(user_id, friend_id, status)
values
    (1, 2, 'accepted'),
    (2, 1, 'accepted'),
    (1, 3, 'accepted'),
    (3, 1, 'accepted'),
    (2, 3, 'pending');

call sp_adduser(
    'phamvand',
    '123456',
    'vand@example.com'
);

set @new_post_id = 0;

call sp_createpost(
    1,
    'Hôm nay mình vừa hoàn thành bài tập MySQL.',
    @new_post_id
);

select @new_post_id;

call sp_getfriends(1, 10, 0);

select * from vw_userinfo;

select * from vw_poststatistics;