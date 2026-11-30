BEGIN;
SET LOCAL standard_conforming_strings = on;

--
-- Name: activities; Type: TABLE; Schema: public
--

CREATE TABLE public.activities (
    id character varying(100) NOT NULL,
    kind character varying(10) NOT NULL,
    title character varying(80) NOT NULL,
    sport character varying(50) NOT NULL,
    venue character varying(200) NOT NULL,
    city character varying(80) NOT NULL,
    mode character varying(20) NOT NULL,
    starts_at timestamp without time zone NOT NULL,
    duration_minutes integer DEFAULT 120 NOT NULL,
    capacity integer NOT NULL,
    occupied integer DEFAULT 0 NOT NULL,
    price integer DEFAULT 0 NOT NULL,
    owner character varying(100) NOT NULL,
    description text DEFAULT ''::text,
    demo boolean DEFAULT false,
    owner_user_id integer,
    created_at timestamp without time zone DEFAULT now(),
    CONSTRAINT activities_capacity_check CHECK (((capacity >= 2) AND (capacity <= 100))),
    CONSTRAINT activities_duration_minutes_check CHECK (((duration_minutes >= 15) AND (duration_minutes <= 1440))),
    CONSTRAINT activities_kind_check CHECK (((kind)::text = ANY ((ARRAY['room'::character varying, 'event'::character varying])::text[]))),
    CONSTRAINT activities_mode_check CHECK (((mode)::text = ANY ((ARRAY['Kasual'::character varying, 'Berperingkat'::character varying])::text[]))),
    CONSTRAINT activities_price_check CHECK (((price >= 0) AND (price <= 100000000)))
);

--
-- Name: activity_participants; Type: TABLE; Schema: public
--

CREATE TABLE public.activity_participants (
    id integer NOT NULL,
    activity_id character varying(100) NOT NULL,
    user_id integer NOT NULL,
    joined_at timestamp without time zone DEFAULT now()
);

--
-- Name: activity_participants_id_seq; Type: SEQUENCE; Schema: public
--

CREATE SEQUENCE public.activity_participants_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

--
-- Name: activity_participants_id_seq; Type: SEQUENCE OWNED BY; Schema: public
--

ALTER SEQUENCE public.activity_participants_id_seq OWNED BY public.activity_participants.id;

--
-- Name: checkout_previews; Type: TABLE; Schema: public
--

CREATE TABLE public.checkout_previews (
    id integer NOT NULL,
    reference character varying(50) NOT NULL,
    activity_id character varying(100) NOT NULL,
    user_id integer NOT NULL,
    amount integer NOT NULL,
    status character varying(20) DEFAULT 'pending'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    expires_at timestamp without time zone NOT NULL,
    qr_payload text,
    CONSTRAINT checkout_previews_amount_check CHECK (((amount > 0) AND (amount <= 100000000))),
    CONSTRAINT checkout_previews_status_check CHECK (((status)::text = ANY ((ARRAY['pending'::character varying, 'demo_confirmed'::character varying, 'paid'::character varying, 'cancelled'::character varying])::text[])))
);

--
-- Name: checkout_previews_id_seq; Type: SEQUENCE; Schema: public
--

CREATE SEQUENCE public.checkout_previews_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

--
-- Name: checkout_previews_id_seq; Type: SEQUENCE OWNED BY; Schema: public
--

ALTER SEQUENCE public.checkout_previews_id_seq OWNED BY public.checkout_previews.id;

--
-- Name: community_members; Type: TABLE; Schema: public
--

CREATE TABLE public.community_members (
    id integer NOT NULL,
    user_id integer NOT NULL,
    sport character varying(50) NOT NULL,
    joined_at timestamp without time zone DEFAULT now()
);

--
-- Name: community_members_id_seq; Type: SEQUENCE; Schema: public
--

CREATE SEQUENCE public.community_members_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

--
-- Name: community_members_id_seq; Type: SEQUENCE OWNED BY; Schema: public
--

ALTER SEQUENCE public.community_members_id_seq OWNED BY public.community_members.id;

--
-- Name: direct_messages; Type: TABLE; Schema: public
--

CREATE TABLE public.direct_messages (
    id integer NOT NULL,
    sender_id integer NOT NULL,
    receiver_id integer NOT NULL,
    message text NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    is_read boolean DEFAULT false
);

--
-- Name: direct_messages_id_seq; Type: SEQUENCE; Schema: public
--

CREATE SEQUENCE public.direct_messages_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

--
-- Name: direct_messages_id_seq; Type: SEQUENCE OWNED BY; Schema: public
--

ALTER SEQUENCE public.direct_messages_id_seq OWNED BY public.direct_messages.id;

--
-- Name: friends; Type: TABLE; Schema: public
--

CREATE TABLE public.friends (
    id integer NOT NULL,
    user_id integer NOT NULL,
    friend_id integer NOT NULL,
    status character varying(20) DEFAULT 'pending'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    CONSTRAINT friends_status_check CHECK (((status)::text = ANY ((ARRAY['pending'::character varying, 'accepted'::character varying, 'rejected'::character varying])::text[])))
);

--
-- Name: friends_id_seq; Type: SEQUENCE; Schema: public
--

CREATE SEQUENCE public.friends_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

--
-- Name: friends_id_seq; Type: SEQUENCE OWNED BY; Schema: public
--

ALTER SEQUENCE public.friends_id_seq OWNED BY public.friends.id;

--
-- Name: match_results; Type: TABLE; Schema: public
--

CREATE TABLE public.match_results (
    id integer NOT NULL,
    activity_id character varying(100) NOT NULL,
    score_a integer DEFAULT 0 NOT NULL,
    score_b integer DEFAULT 0 NOT NULL,
    status character varying(30) DEFAULT 'Menunggu konfirmasi'::character varying NOT NULL,
    confirmed_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT now(),
    CONSTRAINT match_results_score_a_check CHECK (((score_a >= 0) AND (score_a <= 999))),
    CONSTRAINT match_results_score_b_check CHECK (((score_b >= 0) AND (score_b <= 999))),
    CONSTRAINT match_results_status_check CHECK (((status)::text = ANY ((ARRAY['Menunggu konfirmasi'::character varying, 'Skor berbeda'::character varying, 'Disahkan'::character varying])::text[])))
);

--
-- Name: match_results_id_seq; Type: SEQUENCE; Schema: public
--

CREATE SEQUENCE public.match_results_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

--
-- Name: match_results_id_seq; Type: SEQUENCE OWNED BY; Schema: public
--

ALTER SEQUENCE public.match_results_id_seq OWNED BY public.match_results.id;

--
-- Name: notifications; Type: TABLE; Schema: public
--

CREATE TABLE public.notifications (
    id integer NOT NULL,
    user_id integer NOT NULL,
    title character varying(200) NOT NULL,
    body text DEFAULT ''::text,
    is_read boolean DEFAULT false,
    created_at timestamp without time zone DEFAULT now(),
    type character varying(50) DEFAULT 'general'::character varying,
    action_id character varying(100)
);

--
-- Name: notifications_id_seq; Type: SEQUENCE; Schema: public
--

CREATE SEQUENCE public.notifications_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

--
-- Name: notifications_id_seq; Type: SEQUENCE OWNED BY; Schema: public
--

ALTER SEQUENCE public.notifications_id_seq OWNED BY public.notifications.id;

--
-- Name: players; Type: TABLE; Schema: public
--

CREATE TABLE public.players (
    id character varying(50) NOT NULL,
    name character varying(100) NOT NULL,
    handle character varying(100) NOT NULL,
    sport character varying(50) NOT NULL,
    city character varying(80) NOT NULL,
    level character varying(20) NOT NULL,
    initials character varying(5) NOT NULL,
    user_id integer,
    avatar_url text,
    CONSTRAINT players_level_check CHECK (((level)::text = ANY ((ARRAY['Pemula'::character varying, 'Menengah'::character varying, 'Mahir'::character varying])::text[])))
);

--
-- Name: ranked_matches; Type: TABLE; Schema: public
--

CREATE TABLE public.ranked_matches (
    id integer NOT NULL,
    activity_id character varying(100) NOT NULL,
    team_a_id character varying(100) NOT NULL,
    team_b_id character varying(100),
    created_at timestamp without time zone DEFAULT now()
);

--
-- Name: ranked_matches_id_seq; Type: SEQUENCE; Schema: public
--

CREATE SEQUENCE public.ranked_matches_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

--
-- Name: ranked_matches_id_seq; Type: SEQUENCE OWNED BY; Schema: public
--

ALTER SEQUENCE public.ranked_matches_id_seq OWNED BY public.ranked_matches.id;

--
-- Name: rankings; Type: TABLE; Schema: public
--

CREATE TABLE public.rankings (
    id integer NOT NULL,
    sport character varying(50) NOT NULL,
    type character varying(20) NOT NULL,
    rank integer NOT NULL,
    initials character varying(5) NOT NULL,
    name character varying(100) NOT NULL,
    detail character varying(200) DEFAULT ''::character varying,
    points character varying(20) DEFAULT '0'::character varying,
    highlight boolean DEFAULT false,
    CONSTRAINT rankings_rank_check CHECK ((rank >= 1)),
    CONSTRAINT rankings_type_check CHECK (((type)::text = ANY ((ARRAY['Tim'::character varying, 'Individu'::character varying])::text[])))
);

--
-- Name: rankings_id_seq; Type: SEQUENCE; Schema: public
--

CREATE SEQUENCE public.rankings_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

--
-- Name: rankings_id_seq; Type: SEQUENCE OWNED BY; Schema: public
--

ALTER SEQUENCE public.rankings_id_seq OWNED BY public.rankings.id;

--
-- Name: score_submissions; Type: TABLE; Schema: public
--

CREATE TABLE public.score_submissions (
    id integer NOT NULL,
    result_id integer NOT NULL,
    captain_id character varying(50) NOT NULL,
    score_a integer NOT NULL,
    score_b integer NOT NULL,
    submitted_at timestamp without time zone DEFAULT now(),
    CONSTRAINT score_submissions_score_a_check CHECK (((score_a >= 0) AND (score_a <= 999))),
    CONSTRAINT score_submissions_score_b_check CHECK (((score_b >= 0) AND (score_b <= 999)))
);

--
-- Name: score_submissions_id_seq; Type: SEQUENCE; Schema: public
--

CREATE SEQUENCE public.score_submissions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

--
-- Name: score_submissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public
--

ALTER SEQUENCE public.score_submissions_id_seq OWNED BY public.score_submissions.id;

--
-- Name: teams; Type: TABLE; Schema: public
--

CREATE TABLE public.teams (
    id character varying(100) NOT NULL,
    name character varying(60) NOT NULL,
    captain_id character varying(50) NOT NULL,
    captain_name character varying(100) NOT NULL,
    created_at timestamp without time zone DEFAULT now()
);

--
-- Name: users; Type: TABLE; Schema: public
--

CREATE TABLE public.users (
    id integer NOT NULL,
    email character varying(255) NOT NULL,
    password character varying(255) NOT NULL,
    display_name character varying(100),
    city character varying(80) DEFAULT 'Jakarta Selatan'::character varying,
    sport character varying(50) DEFAULT 'Futsal'::character varying,
    level character varying(20) DEFAULT 'Menengah'::character varying,
    theme character varying(10) DEFAULT 'system'::character varying,
    avatar_url text,
    role character varying(20) DEFAULT 'pemain'::character varying,
    created_at timestamp without time zone DEFAULT now()
);

--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;

--
-- Name: venue_bookings; Type: TABLE; Schema: public
--

CREATE TABLE public.venue_bookings (
    id integer NOT NULL,
    venue_id integer NOT NULL,
    user_id integer NOT NULL,
    starts_at timestamp with time zone DEFAULT (now() + '1 day'::interval) NOT NULL,
    ends_at timestamp with time zone DEFAULT (now() + '1 day 02:00:00'::interval) NOT NULL,
    status character varying(20) DEFAULT 'pending'::character varying NOT NULL,
    notes text DEFAULT ''::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT venue_bookings_status_check CHECK (((status)::text = ANY ((ARRAY['pending'::character varying, 'confirmed'::character varying, 'rejected'::character varying, 'cancelled'::character varying])::text[])))
);

--
-- Name: venue_bookings_id_seq; Type: SEQUENCE; Schema: public
--

CREATE SEQUENCE public.venue_bookings_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

--
-- Name: venue_bookings_id_seq; Type: SEQUENCE OWNED BY; Schema: public
--

ALTER SEQUENCE public.venue_bookings_id_seq OWNED BY public.venue_bookings.id;

--
-- Name: venues; Type: TABLE; Schema: public
--

CREATE TABLE public.venues (
    id integer NOT NULL,
    name character varying(200) NOT NULL,
    sport character varying(50) NOT NULL,
    address character varying(300) NOT NULL,
    description text DEFAULT ''::text,
    owner_user_id integer,
    latitude double precision,
    longitude double precision
);

--
-- Name: venues_id_seq; Type: SEQUENCE; Schema: public
--

CREATE SEQUENCE public.venues_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

--
-- Name: venues_id_seq; Type: SEQUENCE OWNED BY; Schema: public
--

ALTER SEQUENCE public.venues_id_seq OWNED BY public.venues.id;

--
-- Name: activity_participants id; Type: DEFAULT; Schema: public
--

ALTER TABLE ONLY public.activity_participants ALTER COLUMN id SET DEFAULT nextval('public.activity_participants_id_seq'::regclass);

--
-- Name: checkout_previews id; Type: DEFAULT; Schema: public
--

ALTER TABLE ONLY public.checkout_previews ALTER COLUMN id SET DEFAULT nextval('public.checkout_previews_id_seq'::regclass);

--
-- Name: community_members id; Type: DEFAULT; Schema: public
--

ALTER TABLE ONLY public.community_members ALTER COLUMN id SET DEFAULT nextval('public.community_members_id_seq'::regclass);

--
-- Name: direct_messages id; Type: DEFAULT; Schema: public
--

ALTER TABLE ONLY public.direct_messages ALTER COLUMN id SET DEFAULT nextval('public.direct_messages_id_seq'::regclass);

--
-- Name: friends id; Type: DEFAULT; Schema: public
--

ALTER TABLE ONLY public.friends ALTER COLUMN id SET DEFAULT nextval('public.friends_id_seq'::regclass);

--
-- Name: match_results id; Type: DEFAULT; Schema: public
--

ALTER TABLE ONLY public.match_results ALTER COLUMN id SET DEFAULT nextval('public.match_results_id_seq'::regclass);

--
-- Name: notifications id; Type: DEFAULT; Schema: public
--

ALTER TABLE ONLY public.notifications ALTER COLUMN id SET DEFAULT nextval('public.notifications_id_seq'::regclass);

--
-- Name: ranked_matches id; Type: DEFAULT; Schema: public
--

ALTER TABLE ONLY public.ranked_matches ALTER COLUMN id SET DEFAULT nextval('public.ranked_matches_id_seq'::regclass);

--
-- Name: rankings id; Type: DEFAULT; Schema: public
--

ALTER TABLE ONLY public.rankings ALTER COLUMN id SET DEFAULT nextval('public.rankings_id_seq'::regclass);

--
-- Name: score_submissions id; Type: DEFAULT; Schema: public
--

ALTER TABLE ONLY public.score_submissions ALTER COLUMN id SET DEFAULT nextval('public.score_submissions_id_seq'::regclass);

--
-- Name: users id; Type: DEFAULT; Schema: public
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);

--
-- Name: venue_bookings id; Type: DEFAULT; Schema: public
--

ALTER TABLE ONLY public.venue_bookings ALTER COLUMN id SET DEFAULT nextval('public.venue_bookings_id_seq'::regclass);

--
-- Name: venues id; Type: DEFAULT; Schema: public
--

ALTER TABLE ONLY public.venues ALTER COLUMN id SET DEFAULT nextval('public.venues_id_seq'::regclass);

--
-- Data for Name: activities; Type: TABLE DATA; Schema: public
--

INSERT INTO public.activities (id, kind, title, sport, venue, city, mode, starts_at, duration_minutes, capacity, occupied, price, owner, description, demo, owner_user_id, created_at) VALUES
    ('room-biliar', 'room', 'Biliar akhir pekan', 'Biliar', 'Biliar Fatmawati', 'Jakarta Selatan', 'Kasual', '2026-11-28 13:52:37.744327', '120', '4', '2', '50000', 'Bayu', 'Latihan biliar santai, bergantian bermain dan saling belajar.', 't', NULL, '2026-11-23 18:52:37.744327'),
    ('room-voli', 'room', 'Voli Sore GBK', 'Voli', 'Voli Senayan', 'Jakarta Pusat', 'Kasual', '2026-11-26 11:11:16.159472', '120', '12', '4', '20000', 'Budi Santoso', 'Main voli santai sore. Campur cowok-cewek, semua level boleh ikutan.', 't', NULL, '2026-11-23 19:11:16.159472'),
    ('room-padel', 'room', 'Padel Friendly Match', 'Padel', 'Padel Kemang', 'Jakarta Selatan', 'Kasual', '2026-11-27 13:11:16.159472', '90', '4', '2', '85000', 'Clara Wijaya', 'Sparing padel 2v2. Raket sudah disediakan di lokasi jika belum punya.', 't', NULL, '2026-11-23 19:11:16.159472'),
    ('room-soccer', 'room', 'Mini Soccer 7v7 Malam', 'Sepak Bola', 'Mini Soccer BSD', 'Tangerang Selatan', 'Kasual', '2026-11-28 15:11:16.159472', '120', '14', '8', '45000', 'Dimas Anggara', 'Fun football 7v7. Rompi dan bola sudah disiapkan.', 't', NULL, '2026-11-23 19:11:16.159472'),
    ('act-1795496360853308', 'room', 'Futsal Malam Bareng Faris', 'Futsal', 'Futsal Cilandak Town', 'Bogor', 'Kasual', '2026-11-25 04:59:20', '120', '10', '1', '35000', 'Faris Daffa', 'Ayo main santai malam jumat.', 'f', '2', '2026-11-24 04:59:20.857629'),
    ('room-basket', 'room', 'Basket Jumat malam', 'Basket', 'Basket Bulungan', 'Jakarta Selatan', 'Kasual', '2026-11-27 14:52:37.744327', '120', '10', '7', '25000', 'Tim Bulungan', 'Main basket kasual bersama. Terbuka untuk pemula dan menengah.', 't', NULL, '2026-11-23 18:52:37.744327'),
    ('room-cilandak', 'room', 'Futsal Cilandak Berperingkat', 'Futsal', 'Futsal Cilandak', 'Jakarta Selatan', 'Berperingkat', '2026-11-25 13:52:37.744327', '120', '10', '5', '35000', 'Tim Rizky', 'Cari rekan main futsal. Semua pemain wajib hadir tepat waktu. Pembagian biaya lapangan dilakukan langsung di lokasi.', 't', NULL, '2026-11-23 18:52:37.744327'),
    ('act-1795496400537603', 'event', 'cup bbt', 'Futsal', 'legacy', 'Bogor', 'Berperingkat', '2026-11-25 12:00:00', '120', '10', '2', '25000', 'Faris Daffa', 'tarkam', 'f', NULL, '2026-11-24 05:00:00.538928'),
    ('event-cilandak', 'event', 'Futsal Cilandak Cup', 'Futsal', 'Futsal Cilandak', 'Jakarta Selatan', 'Berperingkat', '2026-12-01 03:52:37.744327', '360', '16', '7', '75000', 'Cilandak Sport Club', 'Turnamen kompetitif. Datang 30 menit sebelum jadwal, gunakan sepatu futsal, dan junjung sportivitas.', 't', NULL, '2026-11-23 18:52:37.744327'),
    ('room-badminton', 'room', 'Mabar Badminton Kuningan', 'Bulu Tangkis', 'Badminton Kuningan', 'Jakarta Selatan', 'Berperingkat', '2026-11-26 14:11:16.159472', '120', '8', '4', '30000', 'Hendra Setiawan', 'Sparing ganda bulutangkis. Shuttlecock disediakan panitia.', 't', NULL, '2026-11-23 19:11:16.159472');

--
-- Data for Name: activity_participants; Type: TABLE DATA; Schema: public
--

INSERT INTO public.activity_participants (id, activity_id, user_id, joined_at) VALUES
    ('1', 'act-1795496360853308', '2', '2026-11-24 04:59:20.865855'),
    ('2', 'room-cilandak', '4', '2026-11-24 12:20:42.607949'),
    ('3', 'room-basket', '7', '2026-11-24 12:32:26.728018'),
    ('4', 'room-cilandak', '1', '2026-11-24 13:47:11.137922'),
    ('5', 'act-1795496400537603', '1', '2026-11-24 13:51:52.199029'),
    ('6', 'event-cilandak', '1', '2026-11-24 13:53:57.656758'),
    ('7', 'room-badminton', '1', '2026-11-24 14:15:47.699121');

--
-- Data for Name: checkout_previews; Type: TABLE DATA; Schema: public
--

INSERT INTO public.checkout_previews (id, reference, activity_id, user_id, amount, status, created_at, expires_at, qr_payload) VALUES
    ('1', 'KLIK-HOGJT1FP3P', 'room-cilandak', '4', '35000', 'paid', '2026-11-24 19:20:42.563029', '2026-11-24 19:35:42.563029', NULL),
    ('2', 'KLIK-HOGK4O90TE', 'room-basket', '7', '25000', 'paid', '2026-11-24 19:32:26.010722', '2026-11-24 19:47:26.010722', NULL),
    ('3', 'KLIK-HOGKCUEN2V', 'room-cilandak', '2', '35000', 'pending', '2026-11-24 19:40:40.079959', '2026-11-24 19:55:40.079959', NULL),
    ('4', 'KLIK-1795528025690', 'room-cilandak', '1', '35000', 'paid', '2026-11-24 20:47:05.690703', '2026-11-24 21:02:05.690703', '00020101021226620014COM.GO-JEK.WWW011993600914311227232200210M1122723220303UKE51440014ID.CO.QRIS.WWW0215AID7385664154610303UKE5204318453033605405350005802ID5908apk klik6006SRAGEN61055721362395028A120261124134705UjjLPNsBacID0703A016304C450'),
    ('5', 'KLIK-1795528224691', 'act-1795496400537603', '1', '25000', 'paid', '2026-11-24 20:50:24.691331', '2026-11-24 21:05:24.691331', '00020101021226620014COM.GO-JEK.WWW011993600914311227232200210M1122723220303UKE51440014ID.CO.QRIS.WWW0215AID7385664154610303UKE5204318453033605405250005802ID5908apk klik6006SRAGEN61055721362395028A120261124135024Ipw0bdZ471ID0703A01630422B4'),
    ('6', 'KLIK-1795528383524', 'event-cilandak', '1', '75000', 'paid', '2026-11-24 20:53:03.524392', '2026-11-24 21:08:03.524392', '00020101021226620014COM.GO-JEK.WWW011993600914311227232200210M1122723220303UKE51440014ID.CO.QRIS.WWW0215AID7385664154610303UKE5204318453033605405750005802ID5908apk klik6006SRAGEN61055721362395028A120261124135303TdbbFj34MLID0703A0163045D51'),
    ('7', 'KLIK-1795529744405', 'room-badminton', '1', '30000', 'paid', '2026-11-24 21:15:44.405037', '2026-11-24 21:30:44.405037', '00020101021226620014COM.GO-JEK.WWW011993600914311227232200210M1122723220303UKE51440014ID.CO.QRIS.WWW0215AID7385664154610303UKE5204318453033605405300005802ID5908apk klik6006SRAGEN61055721362395028A120261124141544IPzpe6Qs1FID0703A016304CB17');

--
-- Data for Name: community_members; Type: TABLE DATA; Schema: public
--

INSERT INTO public.community_members (id, user_id, sport, joined_at) VALUES
    ('5', '1', 'Futsal', '2026-11-24 14:33:28.543312'),
    ('6', '1', 'Basket', '2026-11-24 14:41:20.957385'),
    ('7', '1', 'Biliar', '2026-11-24 15:42:14.880777');

--
-- Data for Name: direct_messages; Type: TABLE DATA; Schema: public
--

INSERT INTO public.direct_messages (id, sender_id, receiver_id, message, created_at, is_read) VALUES
    ('1', '1', '1', 'Halo bro! Kapan ada waktu mabar lagi?', '2026-11-24 14:47:02.126849', 'f'),
    ('3', '2', '1', 'Halo Rizky! Besok ikut mabar basket kan?', '2026-11-24 22:04:29.026872', 't'),
    ('2', '1', '2', 'BRAY', '2026-11-24 14:57:21.334111', 't'),
    ('4', '1', '2', 'YOI', '2026-11-24 15:22:55.318244', 't'),
    ('5', '1', '2', 'bray', '2026-11-24 15:27:01.130882', 't'),
    ('7', '2', '5', 'oi', '2026-11-24 15:27:54.791145', 't'),
    ('8', '5', '2', 'knp cuy', '2026-11-24 15:28:35.654511', 't'),
    ('9', '2', '5', 'besok basket', '2026-11-24 15:29:14.576656', 't'),
    ('10', '5', '2', 'oke cuy', '2026-11-24 15:29:51.024852', 'f'),
    ('6', '2', '1', 'halo bray', '2026-11-24 15:27:39.587199', 't');

--
-- Data for Name: friends; Type: TABLE DATA; Schema: public
--

INSERT INTO public.friends (id, user_id, friend_id, status, created_at) VALUES
    ('5', '2', '4', 'accepted', '2026-11-23 13:38:33.030698'),
    ('6', '4', '2', 'accepted', '2026-11-23 13:39:03.117887'),
    ('4', '1', '2', 'accepted', '2026-11-23 13:32:19.124144'),
    ('7', '2', '1', 'accepted', '2026-11-23 13:43:50.419385'),
    ('8', '2', '5', 'accepted', '2026-11-23 13:45:00.776895'),
    ('9', '5', '2', 'accepted', '2026-11-23 13:45:31.892474');

--
-- Data for Name: match_results; Type: TABLE DATA; Schema: public
--

-- Tabel kosong pada backup.

--
-- Data for Name: notifications; Type: TABLE DATA; Schema: public
--

INSERT INTO public.notifications (id, user_id, title, body, is_read, created_at, type, action_id) VALUES
    ('1', '4', 'Permintaan Pertemanan', 'faris ingin berteman denganmu. Periksa menu Sosial.', 'f', '2026-11-23 13:17:29.016272', 'general', NULL),
    ('3', '4', 'Permintaan Pertemanan', 'faris ingin berteman denganmu. Periksa menu Sosial.', 'f', '2026-11-23 13:17:59.675575', 'general', NULL),
    ('5', '4', 'Permintaan Pertemanan', 'faris ingin berteman denganmu. Periksa menu Sosial atau terima di sini.', 't', '2026-11-23 13:38:33.056544', 'friend_request', 'faris'),
    ('7', '1', 'Pertemanan Diterima', 'faris telah menerima permintaan pertemananmu. Sekarang kalian berteman!', 'f', '2026-11-23 13:43:50.423021', 'friend_accepted', 'faris'),
    ('6', '2', 'Pertemanan Diterima', 'Rizky Saputra telah menerima permintaan pertemananmu. Sekarang kalian berteman!', 't', '2026-11-23 13:39:03.124102', 'friend_accepted', 'rizky'),
    ('4', '2', 'Permintaan Pertemanan', 'Test User ingin berteman denganmu. Periksa menu Sosial.', 't', '2026-11-23 13:32:19.156634', 'general', NULL),
    ('2', '2', 'Pertemanan Diterima', 'Rizky Saputra telah menerima permintaan pertemananmu. Sekarang kalian berteman!', 't', '2026-11-23 13:17:29.067963', 'general', NULL),
    ('8', '5', 'Permintaan Pertemanan', 'faris ingin berteman denganmu. Periksa menu Sosial atau terima di sini.', 't', '2026-11-23 13:45:00.801207', 'friend_request', 'faris'),
    ('9', '2', 'Pertemanan Diterima', 'Nanda telah menerima permintaan pertemananmu. Sekarang kalian berteman!', 't', '2026-11-23 13:45:31.896221', 'friend_accepted', 'nanda'),
    ('10', '4', 'Pembayaran Sukses!', 'Halo Rizky Saputra, pembayaran sebesar Rp 35000 berhasil dikonfirmasi. Selamat bertanding!', 'f', '2026-11-24 12:20:42.616244', 'payment_success', 'room-cilandak'),
    ('11', '7', 'Pembayaran Sukses!', 'Halo Clara Wijaya, pembayaran sebesar Rp 25000 berhasil dikonfirmasi via Scan QRIS. Selamat bertanding!', 'f', '2026-11-24 12:32:26.735146', 'payment_success', 'room-basket'),
    ('12', '1', 'Pembayaran Sukses!', 'Halo Test User, pembayaran sebesar Rp 35000 berhasil dikonfirmasi (Konfirmasi Pembayaran (Midtrans Sandbox)). Selamat bertanding!', 'f', '2026-11-24 13:47:11.143207', 'payment_success', 'room-cilandak'),
    ('13', '1', 'Pembayaran Sukses!', 'Halo Test User, pembayaran sebesar Rp 25000 berhasil dikonfirmasi (Konfirmasi Pembayaran (Midtrans Sandbox)). Selamat bertanding!', 'f', '2026-11-24 13:51:52.203073', 'payment_success', 'act-1795496400537603'),
    ('14', '1', 'Pembayaran Sukses!', 'Halo Test User, pembayaran sebesar Rp 75000 berhasil dikonfirmasi (Konfirmasi Pembayaran (Midtrans Sandbox)). Selamat bertanding!', 'f', '2026-11-24 13:53:57.662547', 'payment_success', 'event-cilandak'),
    ('15', '1', 'Pembayaran Sukses!', 'Halo Test User, pembayaran sebesar Rp 30000 berhasil dikonfirmasi (Konfirmasi Pembayaran (Midtrans Sandbox)). Selamat bertanding!', 'f', '2026-11-24 14:15:47.705305', 'payment_success', 'room-badminton');

--
-- Data for Name: players; Type: TABLE DATA; Schema: public
--

INSERT INTO public.players (id, name, handle, sport, city, level, initials, user_id, avatar_url) VALUES
    ('test', 'Test User', '@test', 'Futsal', 'Jakarta Selatan', 'Menengah', 'TU', '1', NULL),
    ('faris', 'Faris Daffa', '@faris', 'Futsal', 'Bogor', 'Menengah', 'FD', '2', 'assets/figma/avatar.png'),
    ('clara', 'Clara Wijaya', '@clara.padel', 'Padel', 'Jakarta Barat', 'Pemula', 'CW', '7', 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200&fit=crop&crop=face'),
    ('adi', 'Adi Pratama', '@adi.pratama', 'Futsal', 'Jakarta Selatan', 'Menengah', 'AP', '3', 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&fit=crop&crop=face'),
    ('rizky', 'Rizky Saputra', '@rizky', 'Futsal', 'Bandung', 'Menengah', 'RS', '4', 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200&fit=crop&crop=face'),
    ('nanda', 'Nanda', '@nanda', 'Basket', 'Surabaya', 'Pemula', 'N', '5', 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200&fit=crop&crop=face'),
    ('budi', 'Budi Santoso', '@budi.voli', 'Voli', 'Semarang', 'Mahir', 'BS', '6', 'https://images.unsplash.com/photo-1522075469751-3a6694fb2f61?w=200&fit=crop&crop=face'),
    ('hendra', 'Hendra Setiawan', '@hendra.badminton', 'Bulu Tangkis', 'Tangerang', 'Mahir', 'HS', '8', 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=200&fit=crop&crop=face'),
    ('dimas', 'Dimas Anggara', '@dimas.soccer', 'Sepak Bola', 'Yogyakarta', 'Menengah', 'DA', '9', 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=200&fit=crop&crop=face'),
    ('user-11', 'ujang', '@ujang', 'Futsal', 'Jakarta', 'Menengah', 'U', '11', NULL);

--
-- Data for Name: ranked_matches; Type: TABLE DATA; Schema: public
--

INSERT INTO public.ranked_matches (id, activity_id, team_a_id, team_b_id, created_at) VALUES
    ('1', 'room-cilandak', 'example-team-rizky', NULL, '2026-11-23 18:52:37.754399');

--
-- Data for Name: rankings; Type: TABLE DATA; Schema: public
--

INSERT INTO public.rankings (id, sport, type, rank, initials, name, detail, points, highlight) VALUES
    ('5', 'Basket', 'Tim', '1', 'BB', 'Bulungan Ballers', '18/22 menang - 81%', '1.450', 'f'),
    ('6', 'Basket', 'Tim', '2', 'JK', 'Jakarta Knights', '15/20 menang - 75%', '1.280', 'f'),
    ('7', 'Bulu Tangkis', 'Individu', '1', 'HS', 'Hendra S.', '32/35 menang - 91%', '2.100', 'f'),
    ('8', 'Bulu Tangkis', 'Individu', '2', 'TH', 'Taufik H.', '29/34 menang - 85%', '1.920', 'f'),
    ('9', 'Sepak Bola', 'Tim', '1', 'FC', 'Garuda Muda', '12/15 menang - 80%', '1.150', 'f'),
    ('1', 'Futsal', 'Tim', '1', 'TG', 'Tim Gacor FC', '28/35 menang • 80%', '1.680', 'f'),
    ('2', 'Futsal', 'Tim', '2', 'BS', 'Bogor Squad', '24/32 menang • 75%', '1.520', 'f'),
    ('4', 'Futsal', 'Tim', '4', 'VB', 'Vokasi Bogor (Kamu)', 'Posisi kamu · Futsal', '1.240', 't'),
    ('3', 'Futsal', 'Tim', '3', 'CF', 'Champions FC', '21/30 menang • 70%', '1.360', 'f');

--
-- Data for Name: score_submissions; Type: TABLE DATA; Schema: public
--

-- Tabel kosong pada backup.

--
-- Data for Name: teams; Type: TABLE DATA; Schema: public
--

INSERT INTO public.teams (id, name, captain_id, captain_name, created_at) VALUES
    ('example-team-rizky', 'Tim Rizky', 'rizky', 'Rizky Saputra', '2026-11-23 18:52:37.750425');

--
-- Data for Name: users; Type: TABLE DATA; Schema: public
--

INSERT INTO public.users (id, email, password, display_name, city, sport, level, theme, avatar_url, role, created_at) VALUES
    ('1', 'test@klik.com', 'password123', 'Test User', 'Jakarta Selatan', 'Futsal', 'Menengah', 'system', NULL, 'pemain', '2026-11-29 22:50:55.017455'),
    ('6', 'budi@klik.com', 'password123', 'Budi Santoso', 'Semarang', 'Voli', 'Mahir', 'system', 'https://images.unsplash.com/photo-1522075469751-3a6694fb2f61?w=200&fit=crop&crop=face', 'pemain', '2026-11-29 22:50:55.017455'),
    ('8', 'hendra@klik.com', 'password123', 'Hendra Setiawan', 'Tangerang', 'Bulu Tangkis', 'Mahir', 'system', 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=200&fit=crop&crop=face', 'pemain', '2026-11-29 22:50:55.017455'),
    ('9', 'dimas@klik.com', 'password123', 'Dimas Anggara', 'Yogyakarta', 'Sepak Bola', 'Menengah', 'system', 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=200&fit=crop&crop=face', 'pemain', '2026-11-29 22:50:55.017455'),
    ('11', 'ujang@gmail.com', 'ujang123', 'ujang', 'Jakarta', 'Futsal', 'Menengah', 'system', NULL, 'pemain', '2026-11-29 22:50:55.017455'),
    ('4', 'rizky@klik.com', 'pbkdf2_sha256$210000$VSp/P6ZJhOe71kfVg/HPsg==$vM0JUtrq1TOEUJWHcT8RuDLq0KhlTLaWaT7KuX4eFGI=', 'Rizky Saputra', 'Bandung', 'Futsal', 'Menengah', 'system', 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200&fit=crop&crop=face', 'pemain', '2026-11-29 22:50:55.017455'),
    ('7', 'clara@klik.com', 'pbkdf2_sha256$210000$NSpuPHbMphl5XOcrL3ey4A==$FedAZZhkYJy1jrwhv6wJVlMKz02hUQPNtowx+uaFRcM=', 'Clara Wijaya', 'Jakarta Barat', 'Padel', 'Pemula', 'system', 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200&fit=crop&crop=face', 'pemain', '2026-11-29 22:50:55.017455'),
    ('2', 'faris@gmail.com', 'pbkdf2_sha256$210000$UT7wYq7d86pI7psukXrk6w==$gHO+6WXSB7z3VO61dh0nxTfIUkBzcv49gEN+pXTLJko=', 'Faris Daffa', 'Bogor', 'Futsal', 'Menengah', 'system', 'assets/figma/avatar.png', 'pemain', '2026-11-29 22:50:55.017455'),
    ('5', 'nanda@klik.com', 'pbkdf2_sha256$210000$RiKQQ7q+i7Rj+U9VcNfyBg==$uUqk7WWnV/GVepN35B/Xys5ERmcUaInG+VnRVZwvX/8=', 'Nanda', 'Surabaya', 'Basket', 'Pemula', 'system', 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200&fit=crop&crop=face', 'pemain', '2026-11-29 22:50:55.017455'),
    ('3', 'adi@klik.com', 'pbkdf2_sha256$210000$NzpFbZFxCkHatemeFZ+Seg==$wtIZEdnc1QwP9zDBOHFw9hd60fJjZIz70HUdlStQWdM=', 'Adi Pratama', 'Jakarta Selatan', 'Futsal', 'Menengah', 'system', 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&fit=crop&crop=face', 'admin', '2026-11-29 22:50:55.017455'),
    ('12', 'admin@klik.com', 'password123', 'Admin Pengelola', 'Bogor', 'Futsal', 'Mahir', 'system', NULL, 'admin', '2026-11-29 22:51:53.64296'),
    ('13', 'pemilik@klik.com', 'password123', 'Mitra Lapangan (Pemilik)', 'Jakarta Selatan', 'Futsal', 'Menengah', 'system', NULL, 'pemilik', '2026-11-29 22:51:53.64296'),
    ('14', 'pemain@klik.com', 'password123', 'Pemain KLIK', 'Bogor', 'Futsal', 'Menengah', 'system', NULL, 'pemain', '2026-11-29 22:51:53.64296');

--
-- Data for Name: venue_bookings; Type: TABLE DATA; Schema: public
--

INSERT INTO public.venue_bookings (id, venue_id, user_id, starts_at, ends_at, status, notes, created_at) VALUES
    ('1', '1', '2', '2026-11-30 22:51:53.64296+07', '2026-12-01 00:51:53.64296+07', 'pending', 'Booking sparing futsal 5v5 malam', '2026-11-29 22:51:53.64296+07'),
    ('2', '2', '6', '2026-12-01 22:51:53.64296+07', '2026-12-02 00:51:53.64296+07', 'pending', 'Latihan rutin tim basket', '2026-11-29 22:51:53.64296+07');

--
-- Data for Name: venues; Type: TABLE DATA; Schema: public
--

INSERT INTO public.venues (id, name, sport, address, description, owner_user_id, latitude, longitude) VALUES
    ('3', 'Biliar Fatmawati', 'Biliar', 'Fatmawati, Jakarta Selatan', 'Tempat bermain biliar dengan meja standar internasional. Suasana nyaman dan ber-AC.', NULL, NULL, NULL),
    ('5', 'Padel Kemang', 'Padel', 'Kemang, Jakarta Selatan', 'Klub padel modern dengan 4 lapangan panoramik dan penyewaan raket serta bola.', NULL, NULL, NULL),
    ('6', 'Badminton Kuningan', 'Bulu Tangkis', 'Kuningan, Jakarta Selatan', 'GOR bulutangkis berlantai karpet vinyl dengan 6 lapangan.', NULL, NULL, NULL),
    ('7', 'Mini Soccer BSD', 'Sepak Bola', 'BSD City, Tangerang Selatan', 'Lapangan mini soccer 7v7 berumput sintetis standar FIFA.', NULL, NULL, NULL),
    ('1', 'Futsal Cilandak', 'Futsal', 'Cilandak, Jakarta Selatan', 'Lapangan futsal indoor. Lapangan berstandar dengan rumput sintetis berkualitas.', '13', NULL, NULL),
    ('2', 'Basket Bulungan', 'Basket', 'Kebayoran Baru, Jakarta Selatan', 'Lapangan basket semi-outdoor di kawasan Bulungan. Cocok untuk main kasual dan sparing.', '13', NULL, NULL),
    ('4', 'Voli Senayan', 'Voli', 'Gelora Bung Karno, Senayan, Jakarta Pusat', 'Lapangan voli outdoor dan indoor berstandar PBVSI dengan pencahayaan malam hari.', '13', NULL, NULL);

--
-- Name: activity_participants_id_seq; Type: SEQUENCE SET; Schema: public
--

SELECT pg_catalog.setval('public.activity_participants_id_seq', 7, true);

--
-- Name: checkout_previews_id_seq; Type: SEQUENCE SET; Schema: public
--

SELECT pg_catalog.setval('public.checkout_previews_id_seq', 7, true);

--
-- Name: community_members_id_seq; Type: SEQUENCE SET; Schema: public
--

SELECT pg_catalog.setval('public.community_members_id_seq', 7, true);

--
-- Name: direct_messages_id_seq; Type: SEQUENCE SET; Schema: public
--

SELECT pg_catalog.setval('public.direct_messages_id_seq', 10, true);

--
-- Name: friends_id_seq; Type: SEQUENCE SET; Schema: public
--

SELECT pg_catalog.setval('public.friends_id_seq', 9, true);

--
-- Name: match_results_id_seq; Type: SEQUENCE SET; Schema: public
--

SELECT pg_catalog.setval('public.match_results_id_seq', 1, false);

--
-- Name: notifications_id_seq; Type: SEQUENCE SET; Schema: public
--

SELECT pg_catalog.setval('public.notifications_id_seq', 15, true);

--
-- Name: ranked_matches_id_seq; Type: SEQUENCE SET; Schema: public
--

SELECT pg_catalog.setval('public.ranked_matches_id_seq', 1, true);

--
-- Name: rankings_id_seq; Type: SEQUENCE SET; Schema: public
--

SELECT pg_catalog.setval('public.rankings_id_seq', 9, true);

--
-- Name: score_submissions_id_seq; Type: SEQUENCE SET; Schema: public
--

SELECT pg_catalog.setval('public.score_submissions_id_seq', 1, false);

--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public
--

SELECT pg_catalog.setval('public.users_id_seq', 14, true);

--
-- Name: venue_bookings_id_seq; Type: SEQUENCE SET; Schema: public
--

SELECT pg_catalog.setval('public.venue_bookings_id_seq', 2, true);

--
-- Name: venues_id_seq; Type: SEQUENCE SET; Schema: public
--

SELECT pg_catalog.setval('public.venues_id_seq', 7, true);

--
-- Name: activities activities_pkey; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.activities
    ADD CONSTRAINT activities_pkey PRIMARY KEY (id);

--
-- Name: activity_participants activity_participants_activity_id_user_id_key; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.activity_participants
    ADD CONSTRAINT activity_participants_activity_id_user_id_key UNIQUE (activity_id, user_id);

--
-- Name: activity_participants activity_participants_pkey; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.activity_participants
    ADD CONSTRAINT activity_participants_pkey PRIMARY KEY (id);

--
-- Name: checkout_previews checkout_previews_pkey; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.checkout_previews
    ADD CONSTRAINT checkout_previews_pkey PRIMARY KEY (id);

--
-- Name: checkout_previews checkout_previews_reference_key; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.checkout_previews
    ADD CONSTRAINT checkout_previews_reference_key UNIQUE (reference);

--
-- Name: community_members community_members_pkey; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.community_members
    ADD CONSTRAINT community_members_pkey PRIMARY KEY (id);

--
-- Name: community_members community_members_user_id_sport_key; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.community_members
    ADD CONSTRAINT community_members_user_id_sport_key UNIQUE (user_id, sport);

--
-- Name: direct_messages direct_messages_pkey; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.direct_messages
    ADD CONSTRAINT direct_messages_pkey PRIMARY KEY (id);

--
-- Name: friends friends_pkey; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.friends
    ADD CONSTRAINT friends_pkey PRIMARY KEY (id);

--
-- Name: friends friends_user_id_friend_id_key; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.friends
    ADD CONSTRAINT friends_user_id_friend_id_key UNIQUE (user_id, friend_id);

--
-- Name: match_results match_results_activity_id_key; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.match_results
    ADD CONSTRAINT match_results_activity_id_key UNIQUE (activity_id);

--
-- Name: match_results match_results_pkey; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.match_results
    ADD CONSTRAINT match_results_pkey PRIMARY KEY (id);

--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);

--
-- Name: players players_handle_key; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.players
    ADD CONSTRAINT players_handle_key UNIQUE (handle);

--
-- Name: players players_pkey; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.players
    ADD CONSTRAINT players_pkey PRIMARY KEY (id);

--
-- Name: ranked_matches ranked_matches_activity_id_key; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.ranked_matches
    ADD CONSTRAINT ranked_matches_activity_id_key UNIQUE (activity_id);

--
-- Name: ranked_matches ranked_matches_pkey; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.ranked_matches
    ADD CONSTRAINT ranked_matches_pkey PRIMARY KEY (id);

--
-- Name: rankings rankings_pkey; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.rankings
    ADD CONSTRAINT rankings_pkey PRIMARY KEY (id);

--
-- Name: score_submissions score_submissions_pkey; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.score_submissions
    ADD CONSTRAINT score_submissions_pkey PRIMARY KEY (id);

--
-- Name: score_submissions score_submissions_result_id_captain_id_key; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.score_submissions
    ADD CONSTRAINT score_submissions_result_id_captain_id_key UNIQUE (result_id, captain_id);

--
-- Name: teams teams_pkey; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.teams
    ADD CONSTRAINT teams_pkey PRIMARY KEY (id);

--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);

--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);

--
-- Name: venue_bookings venue_bookings_pkey; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.venue_bookings
    ADD CONSTRAINT venue_bookings_pkey PRIMARY KEY (id);

--
-- Name: venues venues_name_key; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.venues
    ADD CONSTRAINT venues_name_key UNIQUE (name);

--
-- Name: venues venues_pkey; Type: CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.venues
    ADD CONSTRAINT venues_pkey PRIMARY KEY (id);

--
-- Name: idx_activities_city; Type: INDEX; Schema: public
--

CREATE INDEX idx_activities_city ON public.activities USING btree (city);

--
-- Name: idx_activities_kind; Type: INDEX; Schema: public
--

CREATE INDEX idx_activities_kind ON public.activities USING btree (kind);

--
-- Name: idx_activities_sport; Type: INDEX; Schema: public
--

CREATE INDEX idx_activities_sport ON public.activities USING btree (sport);

--
-- Name: idx_activities_starts; Type: INDEX; Schema: public
--

CREATE INDEX idx_activities_starts ON public.activities USING btree (starts_at);

--
-- Name: idx_checkout_user; Type: INDEX; Schema: public
--

CREATE INDEX idx_checkout_user ON public.checkout_previews USING btree (user_id);

--
-- Name: idx_dm_pair; Type: INDEX; Schema: public
--

CREATE INDEX idx_dm_pair ON public.direct_messages USING btree (sender_id, receiver_id, created_at);

--
-- Name: idx_friends_friend; Type: INDEX; Schema: public
--

CREATE INDEX idx_friends_friend ON public.friends USING btree (friend_id);

--
-- Name: idx_friends_user; Type: INDEX; Schema: public
--

CREATE INDEX idx_friends_user ON public.friends USING btree (user_id);

--
-- Name: idx_notifications_user; Type: INDEX; Schema: public
--

CREATE INDEX idx_notifications_user ON public.notifications USING btree (user_id);

--
-- Name: idx_participants_activity; Type: INDEX; Schema: public
--

CREATE INDEX idx_participants_activity ON public.activity_participants USING btree (activity_id);

--
-- Name: idx_participants_user; Type: INDEX; Schema: public
--

CREATE INDEX idx_participants_user ON public.activity_participants USING btree (user_id);

--
-- Name: idx_rankings_sport; Type: INDEX; Schema: public
--

CREATE INDEX idx_rankings_sport ON public.rankings USING btree (sport);

--
-- Name: activities activities_owner_user_id_fkey; Type: FK CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.activities
    ADD CONSTRAINT activities_owner_user_id_fkey FOREIGN KEY (owner_user_id) REFERENCES public.users(id) ON DELETE SET NULL;

--
-- Name: activity_participants activity_participants_activity_id_fkey; Type: FK CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.activity_participants
    ADD CONSTRAINT activity_participants_activity_id_fkey FOREIGN KEY (activity_id) REFERENCES public.activities(id) ON DELETE CASCADE;

--
-- Name: activity_participants activity_participants_user_id_fkey; Type: FK CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.activity_participants
    ADD CONSTRAINT activity_participants_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;

--
-- Name: checkout_previews checkout_previews_activity_id_fkey; Type: FK CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.checkout_previews
    ADD CONSTRAINT checkout_previews_activity_id_fkey FOREIGN KEY (activity_id) REFERENCES public.activities(id) ON DELETE CASCADE;

--
-- Name: checkout_previews checkout_previews_user_id_fkey; Type: FK CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.checkout_previews
    ADD CONSTRAINT checkout_previews_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;

--
-- Name: community_members community_members_user_id_fkey; Type: FK CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.community_members
    ADD CONSTRAINT community_members_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;

--
-- Name: direct_messages direct_messages_receiver_id_fkey; Type: FK CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.direct_messages
    ADD CONSTRAINT direct_messages_receiver_id_fkey FOREIGN KEY (receiver_id) REFERENCES public.users(id) ON DELETE CASCADE;

--
-- Name: direct_messages direct_messages_sender_id_fkey; Type: FK CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.direct_messages
    ADD CONSTRAINT direct_messages_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES public.users(id) ON DELETE CASCADE;

--
-- Name: friends friends_friend_id_fkey; Type: FK CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.friends
    ADD CONSTRAINT friends_friend_id_fkey FOREIGN KEY (friend_id) REFERENCES public.users(id) ON DELETE CASCADE;

--
-- Name: friends friends_user_id_fkey; Type: FK CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.friends
    ADD CONSTRAINT friends_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;

--
-- Name: match_results match_results_activity_id_fkey; Type: FK CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.match_results
    ADD CONSTRAINT match_results_activity_id_fkey FOREIGN KEY (activity_id) REFERENCES public.activities(id) ON DELETE CASCADE;

--
-- Name: notifications notifications_user_id_fkey; Type: FK CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;

--
-- Name: players players_user_id_fkey; Type: FK CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.players
    ADD CONSTRAINT players_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;

--
-- Name: ranked_matches ranked_matches_activity_id_fkey; Type: FK CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.ranked_matches
    ADD CONSTRAINT ranked_matches_activity_id_fkey FOREIGN KEY (activity_id) REFERENCES public.activities(id) ON DELETE CASCADE;

--
-- Name: ranked_matches ranked_matches_team_a_id_fkey; Type: FK CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.ranked_matches
    ADD CONSTRAINT ranked_matches_team_a_id_fkey FOREIGN KEY (team_a_id) REFERENCES public.teams(id) ON DELETE CASCADE;

--
-- Name: ranked_matches ranked_matches_team_b_id_fkey; Type: FK CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.ranked_matches
    ADD CONSTRAINT ranked_matches_team_b_id_fkey FOREIGN KEY (team_b_id) REFERENCES public.teams(id) ON DELETE SET NULL;

--
-- Name: score_submissions score_submissions_result_id_fkey; Type: FK CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.score_submissions
    ADD CONSTRAINT score_submissions_result_id_fkey FOREIGN KEY (result_id) REFERENCES public.match_results(id) ON DELETE CASCADE;

--
-- Name: teams teams_captain_id_fkey; Type: FK CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.teams
    ADD CONSTRAINT teams_captain_id_fkey FOREIGN KEY (captain_id) REFERENCES public.players(id) ON DELETE CASCADE;

--
-- Name: venue_bookings venue_bookings_user_id_fkey; Type: FK CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.venue_bookings
    ADD CONSTRAINT venue_bookings_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;

--
-- Name: venue_bookings venue_bookings_venue_id_fkey; Type: FK CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.venue_bookings
    ADD CONSTRAINT venue_bookings_venue_id_fkey FOREIGN KEY (venue_id) REFERENCES public.venues(id) ON DELETE CASCADE;

--
-- Name: venues venues_owner_user_id_fkey; Type: FK CONSTRAINT; Schema: public
--

ALTER TABLE ONLY public.venues
    ADD CONSTRAINT venues_owner_user_id_fkey FOREIGN KEY (owner_user_id) REFERENCES public.users(id) ON DELETE SET NULL;

--
-- PostgreSQL database dump complete
--

COMMIT;

-- Gabung venue_bookings dan venues
SELECT 
    vb.id AS id_booking, 
    v.name AS nama_venue, 
    v.sport AS olahraga, 
    vb.status AS status_booking
FROM venue_bookings AS vb
JOIN venues AS v ON vb.venue_id = v.id;

-- Gabung checkout_previews dan activities
SELECT 
    cp.reference AS kode_transaksi, 
    a.title AS nama_aktivitas, 
    a.sport AS olahraga, 
    cp.status AS status_bayar
FROM checkout_previews AS cp
JOIN activities AS a ON cp.activity_id = a.id;

-- Gabung players dan users
SELECT 
    p.id AS id_pemain, 
    p.name AS nama_pemain, 
    u.email AS email_akun, 
    u.role AS peran
FROM players AS p
JOIN users AS u ON p.user_id = u.id;

-- tampilin id dan title aktivitas yang memiliki amount lebih besar sama dengan 35000
-- INNER JOIN
SELECT
    activities.title,
    activities.id,
    checkout_previews.amount,
    checkout_previews.status
FROM activities
INNER JOIN checkout_previews ON checkout_previews.activity_id = activities.id
WHERE checkout_previews.amount >= 35000;

-- tampilin id dan display_name user yang memiliki amount lebih besar sama dengan 35000
-- INNER JOIN
SELECT
    users.display_name,
    users.id,
    checkout_previews.reference,
    checkout_previews.amount
FROM users
INNER JOIN checkout_previews ON checkout_previews.user_id = users.id
WHERE checkout_previews.amount >= 35000;

-- tampilkan setiap status pembayaran, jumlah transaksinya, dan jumlah bayarnya
SELECT
    status AS status_pembayaran,
    COUNT(id) AS jumlah_transaksi,
    SUM(amount) AS total_bayar
FROM checkout_previews
GROUP BY status;

-- Gabung users dan players
-- INNER JOIN WHERE
SELECT
    u.id AS id_user,
    u.email,
    p.name AS nama_pemain,
    p.sport AS olahraga
FROM users AS u
INNER JOIN players AS p ON p.user_id = u.id
WHERE u.id > 1;

-- Gabung venue_bookings dan venues
-- INNER JOIN WHERE
SELECT
    vb.id AS id_booking,
    v.name AS nama_venue,
    vb.status,
    vb.notes
FROM venue_bookings AS vb
INNER JOIN venues AS v ON vb.venue_id = v.id
WHERE vb.id > 1;

-- Pakai JOIN ke users 'DIBATALKAN'
SELECT
    u.display_name AS nama,
    vb.id AS no_booking,
    vb.status
FROM venue_bookings AS vb
INNER JOIN users AS u ON vb.user_id = u.id
WHERE vb.status = 'cancelled';

-- 1 Tabel Saja (Kalau cuma disuruh SELECT ... WHERE tanpa JOIN) 'DIBATALKAN'
SELECT
    id,
    reference AS no_transaksi,
    status
FROM checkout_previews
WHERE status = 'cancelled';