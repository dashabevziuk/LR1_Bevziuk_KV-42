BEGIN;

DROP TABLE IF EXISTS public.lease    CASCADE;
DROP TABLE IF EXISTS public.property CASCADE;
DROP TABLE IF EXISTS public.landlord CASCADE;
DROP TABLE IF EXISTS public.tenant   CASCADE;
DROP TABLE IF EXISTS public.agent    CASCADE;

-- Орендодавці (власники житла)
CREATE TABLE IF NOT EXISTS public.landlord
(
    landlord_id integer NOT NULL,
    first_name  character varying(30) NOT NULL,
    last_name   character varying(30) NOT NULL,
    phone       character varying(20) NOT NULL,
    CONSTRAINT landlord_pkey PRIMARY KEY (landlord_id),
    CONSTRAINT landlord_phone_key UNIQUE (phone)
);

-- Житлові об'єкти (зв'язок «Володіє» з орендодавцем, 1:M)
CREATE TABLE IF NOT EXISTS public.property
(
    property_id   integer NOT NULL,
    landlord_id   integer NOT NULL,
    city          character varying(40) NOT NULL,
    address       character varying(100) NOT NULL,
    rooms         integer NOT NULL,
    area          numeric(6, 2) NOT NULL,
    monthly_price numeric(10, 2) NOT NULL,
    CONSTRAINT property_pkey PRIMARY KEY (property_id)
);

-- Орендарі
CREATE TABLE IF NOT EXISTS public.tenant
(
    tenant_id  integer NOT NULL,
    first_name character varying(30) NOT NULL,
    last_name  character varying(30) NOT NULL,
    email      character varying(60) NOT NULL,
    CONSTRAINT tenant_pkey PRIMARY KEY (tenant_id),
    CONSTRAINT tenant_email_key UNIQUE (email)
);

-- Ріелтори
CREATE TABLE IF NOT EXISTS public.agent
(
    agent_id   integer NOT NULL,
    first_name character varying(30) NOT NULL,
    last_name  character varying(30) NOT NULL,
    agency     character varying(60) NOT NULL,
    CONSTRAINT agent_pkey PRIMARY KEY (agent_id)
);

-- Договори оренди (тернарний зв'язок Орендар – Об'єкт – Ріелтор)
CREATE TABLE IF NOT EXISTS public.lease
(
    lease_id     integer NOT NULL,
    tenant_id    integer NOT NULL,
    property_id  integer NOT NULL,
    agent_id     integer NOT NULL,
    start_date   date NOT NULL,
    end_date     date NOT NULL,
    monthly_rent numeric(10, 2) NOT NULL,
    deposit      numeric(10, 2) NOT NULL,
    status       character varying(20) NOT NULL,
    CONSTRAINT lease_pkey PRIMARY KEY (lease_id)
);

-- Зовнішні ключі
ALTER TABLE IF EXISTS public.property
    ADD CONSTRAINT property_landlord_fkey FOREIGN KEY (landlord_id)
    REFERENCES public.landlord (landlord_id) MATCH SIMPLE
    ON UPDATE NO ACTION
    ON DELETE NO ACTION;

ALTER TABLE IF EXISTS public.lease
    ADD CONSTRAINT lease_tenant_fkey FOREIGN KEY (tenant_id)
    REFERENCES public.tenant (tenant_id) MATCH SIMPLE
    ON UPDATE NO ACTION
    ON DELETE NO ACTION;

ALTER TABLE IF EXISTS public.lease
    ADD CONSTRAINT lease_property_fkey FOREIGN KEY (property_id)
    REFERENCES public.property (property_id) MATCH SIMPLE
    ON UPDATE NO ACTION
    ON DELETE NO ACTION;

ALTER TABLE IF EXISTS public.lease
    ADD CONSTRAINT lease_agent_fkey FOREIGN KEY (agent_id)
    REFERENCES public.agent (agent_id) MATCH SIMPLE
    ON UPDATE NO ACTION
    ON DELETE NO ACTION;

-- Тестові дані
INSERT INTO public.landlord (landlord_id, first_name, last_name, phone) VALUES
    (1, 'Олег',   'Гнатюк',   '+380671112233'),
    (2, 'Тетяна', 'Савчук',   '+380502223344'),
    (3, 'Василь', 'Онищенко', '+380933334455');

INSERT INTO public.property (property_id, landlord_id, city, address, rooms, area, monthly_price) VALUES
    (1, 1, 'Київ',   'вул. Січових Стрільців, 21, кв. 14', 1, 38.50, 14000.00),
    (2, 1, 'Київ',   'просп. Перемоги, 67, кв. 102',       2, 56.00, 19500.00),
    (3, 2, 'Львів',  'вул. Городоцька, 155, кв. 7',        2, 61.30, 16000.00),
    (4, 3, 'Київ',   'вул. Драгоманова, 4, кв. 58',        3, 84.20, 25000.00),
    (5, 3, 'Ірпінь', 'вул. Університетська, 2, кв. 33',    1, 41.00, 11000.00);

INSERT INTO public.tenant (tenant_id, first_name, last_name, email) VALUES
    (1, 'Ольга',  'Захарченко', 'o.zakharchenko@gmail.com'),
    (2, 'Максим', 'Литвиненко', 'm.lytvynenko@ukr.net'),
    (3, 'Анна',   'Кравець',    'anna.kravets@gmail.com'),
    (4, 'Богдан', 'Яковенко',   'b.yakovenko@i.ua');

INSERT INTO public.agent (agent_id, first_name, last_name, agency) VALUES
    (1, 'Ірина',  'Мазур',     'Rieltor Group'),
    (2, 'Сергій', 'Павлюк',    'Київ Нерухомість'),
    (3, 'Юлія',   'Гордієнко', 'Rieltor Group');

INSERT INTO public.lease (lease_id, tenant_id, property_id, agent_id, start_date, end_date, monthly_rent, deposit, status) VALUES
    (1, 1, 1, 1, '2025-09-01', '2026-08-31', 14000.00, 14000.00, 'Завершений'),
    (2, 1, 2, 2, '2026-09-01', '2027-08-31', 19000.00, 19000.00, 'Активний'),
    (3, 2, 3, 3, '2026-03-15', '2027-03-14', 16000.00, 16000.00, 'Активний'),
    (4, 3, 4, 2, '2026-10-01', '2027-09-30', 24500.00, 49000.00, 'Активний'),
    (5, 4, 5, 1, '2026-01-10', '2026-07-09', 11000.00, 11000.00, 'Розірваний'),
    (6, 2, 1, 3, '2026-09-15', '2027-09-14', 14500.00, 14500.00, 'Активний');

COMMIT;

-- Перевірка
SELECT 'landlord' AS t, count(*) FROM public.landlord
UNION ALL SELECT 'property', count(*) FROM public.property
UNION ALL SELECT 'tenant',   count(*) FROM public.tenant
UNION ALL SELECT 'agent',    count(*) FROM public.agent
UNION ALL SELECT 'lease',    count(*) FROM public.lease;
