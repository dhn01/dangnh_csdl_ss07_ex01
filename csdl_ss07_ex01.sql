-- Tạo bảng
CREATE TABLE book
(
    book_id     SERIAL PRIMARY KEY,
    title       VARCHAR(255),
    author      VARCHAR(100),
    genre       VARCHAR(50),
    price       DECIMAL(10, 2),
    description TEXT,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tạo các chỉ mục phù hợp để tối ưu truy vấn sau:
select *
from book
where author ilike '%Rowling%';

select *
from book
where genre = 'Fantasy';

create extension if not exists pg_trgm;
create index if not exists idx_book_author on book using gin (author gin_trgm_ops);

create index if not exists idx_book_genre on book using hash (genre);
-- So sánh thời gian truy vấn trước và sau khi tạo Index (dùng EXPLAIN ANALYZE)
explain analyze
select *
from book
where author ilike '%Rowling%';

explain analyze
select *
from book
where genre = 'Fantasy';
-- Thử nghiệm các loại chỉ mục khác nhau:
-- B-tree cho genre
create index if not exists idx_book_genre_b_tree on book (genre);

-- GIN cho title hoặc description (phục vụ tìm kiếm full-text)
create index if not exists idx_book_title on book using gin (to_tsvector('simple', title || ' ' || description));

-- Tạo một Clustered Index (sử dụng lệnh CLUSTER) trên bảng book theo cột genre và kiểm tra sự khác biệt trong hiệu suất
cluster book using idx_book_genre_b_tree;
