--
-- PostgreSQL database dump
--

-- Dumped from database version 15.4 (Debian 15.4-1.pgdg110+1)
-- Dumped by pg_dump version 15.4 (Debian 15.4-1.pgdg110+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: public; Type: SCHEMA; Schema: -; Owner: gojio
--

-- *not* creating schema, since initdb creates it


ALTER SCHEMA public OWNER TO gojio;

--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: gojio
--

COMMENT ON SCHEMA public IS '';


--
-- Name: tiger; Type: SCHEMA; Schema: -; Owner: gojio
--

CREATE SCHEMA tiger;


ALTER SCHEMA tiger OWNER TO gojio;

--
-- Name: tiger_data; Type: SCHEMA; Schema: -; Owner: gojio
--

CREATE SCHEMA tiger_data;


ALTER SCHEMA tiger_data OWNER TO gojio;

--
-- Name: topology; Type: SCHEMA; Schema: -; Owner: gojio
--

CREATE SCHEMA topology;


ALTER SCHEMA topology OWNER TO gojio;

--
-- Name: SCHEMA topology; Type: COMMENT; Schema: -; Owner: gojio
--

COMMENT ON SCHEMA topology IS 'PostGIS Topology schema';


--
-- Name: postgis; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS postgis WITH SCHEMA public;


--
-- Name: EXTENSION postgis; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION postgis IS 'PostGIS geometry and geography spatial types and functions';


--
-- Name: ActivityCategory; Type: TYPE; Schema: public; Owner: gojio
--

CREATE TYPE public."ActivityCategory" AS ENUM (
    'SPORTS',
    'ARTS',
    'CULTURE',
    'FOOD',
    'WELLNESS',
    'EDUCATION',
    'VOLUNTEERING',
    'FAMILY',
    'OTHER'
);


ALTER TYPE public."ActivityCategory" OWNER TO gojio;

--
-- Name: ActivityStatus; Type: TYPE; Schema: public; Owner: gojio
--

CREATE TYPE public."ActivityStatus" AS ENUM (
    'DRAFT',
    'PUBLISHED',
    'CANCELLED',
    'COMPLETED'
);


ALTER TYPE public."ActivityStatus" OWNER TO gojio;

--
-- Name: ConnectionStatus; Type: TYPE; Schema: public; Owner: gojio
--

CREATE TYPE public."ConnectionStatus" AS ENUM (
    'ACTIVE',
    'CLOSED'
);


ALTER TYPE public."ConnectionStatus" OWNER TO gojio;

--
-- Name: ConnectionType; Type: TYPE; Schema: public; Owner: gojio
--

CREATE TYPE public."ConnectionType" AS ENUM (
    'PRIVATE',
    'GROUP'
);


ALTER TYPE public."ConnectionType" OWNER TO gojio;

--
-- Name: DataSourceType; Type: TYPE; Schema: public; Owner: gojio
--

CREATE TYPE public."DataSourceType" AS ENUM (
    'GOVERNMENT_API',
    'USER_GENERATED'
);


ALTER TYPE public."DataSourceType" OWNER TO gojio;

--
-- Name: MessagePermission; Type: TYPE; Schema: public; Owner: gojio
--

CREATE TYPE public."MessagePermission" AS ENUM (
    'EVERYONE',
    'CONNECTIONS_ONLY',
    'NOBODY'
);


ALTER TYPE public."MessagePermission" OWNER TO gojio;

--
-- Name: MessageType; Type: TYPE; Schema: public; Owner: gojio
--

CREATE TYPE public."MessageType" AS ENUM (
    'TEXT',
    'SYSTEM'
);


ALTER TYPE public."MessageType" OWNER TO gojio;

--
-- Name: NotificationType; Type: TYPE; Schema: public; Owner: gojio
--

CREATE TYPE public."NotificationType" AS ENUM (
    'MESSAGE',
    'CONNECTION_REQUEST',
    'REQUEST_ACCEPTED',
    'REQUEST_DECLINED',
    'INTEREST_MATCH',
    'ACTIVITY_UPDATE',
    'ACTIVITY_CANCELLED',
    'SYSTEM'
);


ALTER TYPE public."NotificationType" OWNER TO gojio;

--
-- Name: RequestStatus; Type: TYPE; Schema: public; Owner: gojio
--

CREATE TYPE public."RequestStatus" AS ENUM (
    'PENDING',
    'ACCEPTED',
    'DECLINED',
    'CANCELLED',
    'EXPIRED'
);


ALTER TYPE public."RequestStatus" OWNER TO gojio;

--
-- Name: SyncStatus; Type: TYPE; Schema: public; Owner: gojio
--

CREATE TYPE public."SyncStatus" AS ENUM (
    'STARTED',
    'SUCCESS',
    'PARTIAL_SUCCESS',
    'FAILED'
);


ALTER TYPE public."SyncStatus" OWNER TO gojio;

--
-- Name: UserRole; Type: TYPE; Schema: public; Owner: gojio
--

CREATE TYPE public."UserRole" AS ENUM (
    'USER',
    'ADMIN'
);


ALTER TYPE public."UserRole" OWNER TO gojio;

--
-- Name: VisibilityLevel; Type: TYPE; Schema: public; Owner: gojio
--

CREATE TYPE public."VisibilityLevel" AS ENUM (
    'PUBLIC',
    'NEIGHBOURS_ONLY',
    'PRIVATE'
);


ALTER TYPE public."VisibilityLevel" OWNER TO gojio;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: activities; Type: TABLE; Schema: public; Owner: gojio
--

CREATE TABLE public.activities (
    activity_id integer NOT NULL,
    title text NOT NULL,
    description text NOT NULL,
    category public."ActivityCategory" NOT NULL,
    address text NOT NULL,
    latitude double precision NOT NULL,
    longitude double precision NOT NULL,
    start_time timestamp(3) without time zone NOT NULL,
    end_time timestamp(3) without time zone NOT NULL,
    external_link text,
    status public."ActivityStatus" DEFAULT 'DRAFT'::public."ActivityStatus" NOT NULL,
    data_source_type public."DataSourceType" DEFAULT 'USER_GENERATED'::public."DataSourceType" NOT NULL,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp(3) without time zone NOT NULL,
    organiser_id integer NOT NULL,
    data_source_id integer,
    planning_area text
);


ALTER TABLE public.activities OWNER TO gojio;

--
-- Name: activities_activity_id_seq; Type: SEQUENCE; Schema: public; Owner: gojio
--

CREATE SEQUENCE public.activities_activity_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.activities_activity_id_seq OWNER TO gojio;

--
-- Name: activities_activity_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: gojio
--

ALTER SEQUENCE public.activities_activity_id_seq OWNED BY public.activities.activity_id;


--
-- Name: activity_images; Type: TABLE; Schema: public; Owner: gojio
--

CREATE TABLE public.activity_images (
    image_id integer NOT NULL,
    activity_id integer NOT NULL,
    image_url text NOT NULL,
    file_name text NOT NULL
);


ALTER TABLE public.activity_images OWNER TO gojio;

--
-- Name: activity_images_image_id_seq; Type: SEQUENCE; Schema: public; Owner: gojio
--

CREATE SEQUENCE public.activity_images_image_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.activity_images_image_id_seq OWNER TO gojio;

--
-- Name: activity_images_image_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: gojio
--

ALTER SEQUENCE public.activity_images_image_id_seq OWNED BY public.activity_images.image_id;


--
-- Name: activity_import_records; Type: TABLE; Schema: public; Owner: gojio
--

CREATE TABLE public.activity_import_records (
    import_record_id integer NOT NULL,
    activity_id integer NOT NULL,
    data_source_id integer NOT NULL,
    external_item_id text NOT NULL,
    last_imported_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    is_current boolean DEFAULT true NOT NULL
);


ALTER TABLE public.activity_import_records OWNER TO gojio;

--
-- Name: activity_import_records_import_record_id_seq; Type: SEQUENCE; Schema: public; Owner: gojio
--

CREATE SEQUENCE public.activity_import_records_import_record_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.activity_import_records_import_record_id_seq OWNER TO gojio;

--
-- Name: activity_import_records_import_record_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: gojio
--

ALTER SEQUENCE public.activity_import_records_import_record_id_seq OWNED BY public.activity_import_records.import_record_id;


--
-- Name: analytics_snapshots; Type: TABLE; Schema: public; Owner: gojio
--

CREATE TABLE public.analytics_snapshots (
    snapshot_id integer NOT NULL,
    activity_id integer NOT NULL,
    period_start timestamp(3) without time zone NOT NULL,
    period_end timestamp(3) without time zone NOT NULL,
    view_count integer DEFAULT 0 NOT NULL,
    interest_count integer DEFAULT 0 NOT NULL,
    connection_count integer DEFAULT 0 NOT NULL,
    generated_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.analytics_snapshots OWNER TO gojio;

--
-- Name: analytics_snapshots_snapshot_id_seq; Type: SEQUENCE; Schema: public; Owner: gojio
--

CREATE SEQUENCE public.analytics_snapshots_snapshot_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.analytics_snapshots_snapshot_id_seq OWNER TO gojio;

--
-- Name: analytics_snapshots_snapshot_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: gojio
--

ALTER SEQUENCE public.analytics_snapshots_snapshot_id_seq OWNED BY public.analytics_snapshots.snapshot_id;


--
-- Name: connection_members; Type: TABLE; Schema: public; Owner: gojio
--

CREATE TABLE public.connection_members (
    connection_member_id integer NOT NULL,
    connection_id integer NOT NULL,
    participant_id integer NOT NULL,
    joined_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    left_at timestamp(3) without time zone,
    is_active boolean DEFAULT true NOT NULL
);


ALTER TABLE public.connection_members OWNER TO gojio;

--
-- Name: connection_members_connection_member_id_seq; Type: SEQUENCE; Schema: public; Owner: gojio
--

CREATE SEQUENCE public.connection_members_connection_member_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.connection_members_connection_member_id_seq OWNER TO gojio;

--
-- Name: connection_members_connection_member_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: gojio
--

ALTER SEQUENCE public.connection_members_connection_member_id_seq OWNED BY public.connection_members.connection_member_id;


--
-- Name: connection_requests; Type: TABLE; Schema: public; Owner: gojio
--

CREATE TABLE public.connection_requests (
    request_id integer NOT NULL,
    sender_id integer NOT NULL,
    receiver_id integer NOT NULL,
    activity_id integer NOT NULL,
    personal_message text,
    status public."RequestStatus" DEFAULT 'PENDING'::public."RequestStatus" NOT NULL,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    responded_at timestamp(3) without time zone,
    expires_at timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.connection_requests OWNER TO gojio;

--
-- Name: connection_requests_request_id_seq; Type: SEQUENCE; Schema: public; Owner: gojio
--

CREATE SEQUENCE public.connection_requests_request_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.connection_requests_request_id_seq OWNER TO gojio;

--
-- Name: connection_requests_request_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: gojio
--

ALTER SEQUENCE public.connection_requests_request_id_seq OWNED BY public.connection_requests.request_id;


--
-- Name: connections; Type: TABLE; Schema: public; Owner: gojio
--

CREATE TABLE public.connections (
    connection_id integer NOT NULL,
    activity_id integer NOT NULL,
    created_from_request_id integer,
    connection_type public."ConnectionType" DEFAULT 'PRIVATE'::public."ConnectionType" NOT NULL,
    status public."ConnectionStatus" DEFAULT 'ACTIVE'::public."ConnectionStatus" NOT NULL,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.connections OWNER TO gojio;

--
-- Name: connections_connection_id_seq; Type: SEQUENCE; Schema: public; Owner: gojio
--

CREATE SEQUENCE public.connections_connection_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.connections_connection_id_seq OWNER TO gojio;

--
-- Name: connections_connection_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: gojio
--

ALTER SEQUENCE public.connections_connection_id_seq OWNED BY public.connections.connection_id;


--
-- Name: data_sources; Type: TABLE; Schema: public; Owner: gojio
--

CREATE TABLE public.data_sources (
    data_source_id integer NOT NULL,
    type public."DataSourceType" NOT NULL,
    name text NOT NULL,
    provider text NOT NULL,
    base_url text NOT NULL,
    last_sync_at timestamp(3) without time zone,
    is_active boolean DEFAULT true NOT NULL
);


ALTER TABLE public.data_sources OWNER TO gojio;

--
-- Name: data_sources_data_source_id_seq; Type: SEQUENCE; Schema: public; Owner: gojio
--

CREATE SEQUENCE public.data_sources_data_source_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.data_sources_data_source_id_seq OWNER TO gojio;

--
-- Name: data_sources_data_source_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: gojio
--

ALTER SEQUENCE public.data_sources_data_source_id_seq OWNED BY public.data_sources.data_source_id;


--
-- Name: interests; Type: TABLE; Schema: public; Owner: gojio
--

CREATE TABLE public.interests (
    interest_id integer NOT NULL,
    participant_id integer NOT NULL,
    activity_id integer NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.interests OWNER TO gojio;

--
-- Name: interests_interest_id_seq; Type: SEQUENCE; Schema: public; Owner: gojio
--

CREATE SEQUENCE public.interests_interest_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.interests_interest_id_seq OWNER TO gojio;

--
-- Name: interests_interest_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: gojio
--

ALTER SEQUENCE public.interests_interest_id_seq OWNED BY public.interests.interest_id;


--
-- Name: message_receipts; Type: TABLE; Schema: public; Owner: gojio
--

CREATE TABLE public.message_receipts (
    receipt_id integer NOT NULL,
    message_id integer NOT NULL,
    recipient_id integer NOT NULL,
    delivered_at timestamp(3) without time zone,
    read_at timestamp(3) without time zone
);


ALTER TABLE public.message_receipts OWNER TO gojio;

--
-- Name: message_receipts_receipt_id_seq; Type: SEQUENCE; Schema: public; Owner: gojio
--

CREATE SEQUENCE public.message_receipts_receipt_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.message_receipts_receipt_id_seq OWNER TO gojio;

--
-- Name: message_receipts_receipt_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: gojio
--

ALTER SEQUENCE public.message_receipts_receipt_id_seq OWNED BY public.message_receipts.receipt_id;


--
-- Name: messages; Type: TABLE; Schema: public; Owner: gojio
--

CREATE TABLE public.messages (
    message_id integer NOT NULL,
    connection_id integer NOT NULL,
    sender_id integer NOT NULL,
    content text NOT NULL,
    sent_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    delivered_at timestamp(3) without time zone,
    message_type public."MessageType" DEFAULT 'TEXT'::public."MessageType" NOT NULL
);


ALTER TABLE public.messages OWNER TO gojio;

--
-- Name: messages_message_id_seq; Type: SEQUENCE; Schema: public; Owner: gojio
--

CREATE SEQUENCE public.messages_message_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.messages_message_id_seq OWNER TO gojio;

--
-- Name: messages_message_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: gojio
--

ALTER SEQUENCE public.messages_message_id_seq OWNED BY public.messages.message_id;


--
-- Name: notifications; Type: TABLE; Schema: public; Owner: gojio
--

CREATE TABLE public.notifications (
    noti_id integer NOT NULL,
    recipient_id integer NOT NULL,
    type public."NotificationType" NOT NULL,
    title text NOT NULL,
    description text NOT NULL,
    related_activity_id integer,
    related_connection_id integer,
    related_request_id integer,
    related_message_id integer,
    is_read boolean DEFAULT false NOT NULL,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.notifications OWNER TO gojio;

--
-- Name: notifications_noti_id_seq; Type: SEQUENCE; Schema: public; Owner: gojio
--

CREATE SEQUENCE public.notifications_noti_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.notifications_noti_id_seq OWNER TO gojio;

--
-- Name: notifications_noti_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: gojio
--

ALTER SEQUENCE public.notifications_noti_id_seq OWNED BY public.notifications.noti_id;


--
-- Name: otp_challenges; Type: TABLE; Schema: public; Owner: gojio
--

CREATE TABLE public.otp_challenges (
    challenge_id text NOT NULL,
    user_id integer NOT NULL,
    code_hash text NOT NULL,
    expires_at timestamp(3) without time zone NOT NULL,
    attempt_count integer DEFAULT 0 NOT NULL,
    max_attempts integer DEFAULT 5 NOT NULL,
    consumed_at timestamp(3) without time zone,
    delivery_target text NOT NULL,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.otp_challenges OWNER TO gojio;

--
-- Name: sync_logs; Type: TABLE; Schema: public; Owner: gojio
--

CREATE TABLE public.sync_logs (
    sync_log_id integer NOT NULL,
    data_source_id integer NOT NULL,
    started_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ended_at timestamp(3) without time zone,
    status public."SyncStatus" DEFAULT 'STARTED'::public."SyncStatus" NOT NULL,
    records_added integer DEFAULT 0 NOT NULL,
    records_updated integer DEFAULT 0 NOT NULL,
    error_summary text
);


ALTER TABLE public.sync_logs OWNER TO gojio;

--
-- Name: sync_logs_sync_log_id_seq; Type: SEQUENCE; Schema: public; Owner: gojio
--

CREATE SEQUENCE public.sync_logs_sync_log_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.sync_logs_sync_log_id_seq OWNER TO gojio;

--
-- Name: sync_logs_sync_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: gojio
--

ALTER SEQUENCE public.sync_logs_sync_log_id_seq OWNED BY public.sync_logs.sync_log_id;


--
-- Name: user_sessions; Type: TABLE; Schema: public; Owner: gojio
--

CREATE TABLE public.user_sessions (
    session_id text NOT NULL,
    user_id integer NOT NULL,
    issued_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    expires_at timestamp(3) without time zone NOT NULL,
    is_active boolean DEFAULT true NOT NULL
);


ALTER TABLE public.user_sessions OWNER TO gojio;

--
-- Name: users; Type: TABLE; Schema: public; Owner: gojio
--

CREATE TABLE public.users (
    user_id integer NOT NULL,
    email text NOT NULL,
    name text NOT NULL,
    pw_hash text NOT NULL,
    role public."UserRole" DEFAULT 'USER'::public."UserRole" NOT NULL,
    planning_area text NOT NULL,
    profile_visibility public."VisibilityLevel" DEFAULT 'PUBLIC'::public."VisibilityLevel" NOT NULL,
    message_permission public."MessagePermission" DEFAULT 'EVERYONE'::public."MessagePermission" NOT NULL,
    location_sharing_enabled boolean DEFAULT true NOT NULL,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp(3) without time zone NOT NULL,
    interest_preferences public."ActivityCategory"[],
    organisation_name text,
    is_verified boolean DEFAULT false NOT NULL,
    latitude double precision,
    longitude double precision
);


ALTER TABLE public.users OWNER TO gojio;

--
-- Name: users_user_id_seq; Type: SEQUENCE; Schema: public; Owner: gojio
--

CREATE SEQUENCE public.users_user_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.users_user_id_seq OWNER TO gojio;

--
-- Name: users_user_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: gojio
--

ALTER SEQUENCE public.users_user_id_seq OWNED BY public.users.user_id;


--
-- Name: activities activity_id; Type: DEFAULT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.activities ALTER COLUMN activity_id SET DEFAULT nextval('public.activities_activity_id_seq'::regclass);


--
-- Name: activity_images image_id; Type: DEFAULT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.activity_images ALTER COLUMN image_id SET DEFAULT nextval('public.activity_images_image_id_seq'::regclass);


--
-- Name: activity_import_records import_record_id; Type: DEFAULT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.activity_import_records ALTER COLUMN import_record_id SET DEFAULT nextval('public.activity_import_records_import_record_id_seq'::regclass);


--
-- Name: analytics_snapshots snapshot_id; Type: DEFAULT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.analytics_snapshots ALTER COLUMN snapshot_id SET DEFAULT nextval('public.analytics_snapshots_snapshot_id_seq'::regclass);


--
-- Name: connection_members connection_member_id; Type: DEFAULT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.connection_members ALTER COLUMN connection_member_id SET DEFAULT nextval('public.connection_members_connection_member_id_seq'::regclass);


--
-- Name: connection_requests request_id; Type: DEFAULT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.connection_requests ALTER COLUMN request_id SET DEFAULT nextval('public.connection_requests_request_id_seq'::regclass);


--
-- Name: connections connection_id; Type: DEFAULT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.connections ALTER COLUMN connection_id SET DEFAULT nextval('public.connections_connection_id_seq'::regclass);


--
-- Name: data_sources data_source_id; Type: DEFAULT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.data_sources ALTER COLUMN data_source_id SET DEFAULT nextval('public.data_sources_data_source_id_seq'::regclass);


--
-- Name: interests interest_id; Type: DEFAULT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.interests ALTER COLUMN interest_id SET DEFAULT nextval('public.interests_interest_id_seq'::regclass);


--
-- Name: message_receipts receipt_id; Type: DEFAULT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.message_receipts ALTER COLUMN receipt_id SET DEFAULT nextval('public.message_receipts_receipt_id_seq'::regclass);


--
-- Name: messages message_id; Type: DEFAULT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.messages ALTER COLUMN message_id SET DEFAULT nextval('public.messages_message_id_seq'::regclass);


--
-- Name: notifications noti_id; Type: DEFAULT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.notifications ALTER COLUMN noti_id SET DEFAULT nextval('public.notifications_noti_id_seq'::regclass);


--
-- Name: sync_logs sync_log_id; Type: DEFAULT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.sync_logs ALTER COLUMN sync_log_id SET DEFAULT nextval('public.sync_logs_sync_log_id_seq'::regclass);


--
-- Name: users user_id; Type: DEFAULT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.users ALTER COLUMN user_id SET DEFAULT nextval('public.users_user_id_seq'::regclass);


--
-- Data for Name: activities; Type: TABLE DATA; Schema: public; Owner: gojio
--

COPY public.activities (activity_id, title, description, category, address, latitude, longitude, start_time, end_time, external_link, status, data_source_type, created_at, updated_at, organiser_id, data_source_id, planning_area) FROM stdin;
31	Bookbinding Workshops by Based Book Arts / Leather Bound Journal	Join us for a 4-hour hands-on workshop where you'll learn the fundamentals of bookbinding and create your own handcrafted leather-bound journal using the long stitch technique.  Participants can personalise their journals by choosing between blank and dotted grid pages and selecting from a variety of thread colours. A curated selection of high-quality, genuine vegetable-tanned leather will be available for use as the journal cover.  At the end of the session, you’ll take home a beautiful and functional piece - perfect as a notebook, sketchbook, or a thoughtful handmade gift.  All materials and tools provided. No experience needed.  Book Size: 160mm x 204mm 176 pages  Paper: 100gsm Acid-free Fountain pen friendly  Accessibility Options: Wheelchair accessible\nGenres: visualArts, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $180	CULTURE	WORK + STORE (71G), 71 LORONG 23 GEYLANG, Singapore 388386	1.31626755493137	103.880856083232	2025-09-18 00:00:00	2026-04-14 00:00:00	https://www.sgculturepass.gov.sg/events/570844?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.303	2026-04-06 08:54:46.654	6	4	Kallang
526	Spork	82 Lorong 23 Geylang\nDate: Sat Apr 04 2026\nTime: 08:00 am\nVenue: Wire EntertainmentAtrixSaturday, Apr 4 from 8 pm to 11 pm	CULTURE	Wire EntertainmentAtrixSaturday, Apr 4 from 8 pm to 11 pm	1.3521	103.8198	2026-04-04 00:00:00	2027-04-04 03:07:25.371	https://www.eventbrite.com/e/spork-tickets-1983237757520	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.371	2026-04-05 12:29:37.203	6	5	Bishan
822	ASIAN POPSICLES (A)	.	CULTURE	767 Upper Serangoon Road, #02-11 Spazio@Kovan, Singapore, 534635, Singapore	1.35469895424795	103.878329825749	2026-04-18 06:30:00	2026-04-18 10:30:00	https://www.eventbrite.sg/e/asian-popsicles-a-tickets-1985652149030	CANCELLED	GOVERNMENT_API	2026-04-05 01:46:01.147	2026-04-05 12:29:37.205	6	5	Hougang
371	SWF25T21	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.549	2027-04-03 03:00:21.549	https://www.sgculturepass.gov.sg/events/SWF25T21?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.549	2026-04-05 12:29:37.207	6	4	Bishan
1	Badminton Meetup @ Toa Payoh Sports Hall	Join us for a friendly badminton session every Saturday morning. All skill levels welcome! Bring your own racket.	SPORTS	Toa Payoh Sports Hall, 297 Lorong 6 Toa Payoh, Singapore 319390	1.3343	103.847	2026-03-30 02:50:24.043	2026-03-30 05:50:24.044	https://www.sportshub.com.sg	PUBLISHED	USER_GENERATED	2026-03-28 02:50:24.045	2026-04-05 13:54:34.099	1	\N	Toa Payoh
100	Eric Lu & Kahchun Wong / Chopin Piano Concerto 1	In his second outing with the SSO this season, trail-blazing Singaporean conductor Kahchun Wong directs the world premiere of a new work by acclaimed Singaporean composer Wang Chenwei. Immerse yourself in the heartfelt Romanticism of Chopin’s Piano Concerto No. 1 with the outstanding Leeds Piano Competition Gold Medallist Eric Lu, before the SSO regroups for Bartók’s modern masterpiece – the Music for Strings, Percussion and Celesta that places percussion and keyboards centre stage flanked by split strings, making for a visually and aurally striking experience.   FEATURING Singapore Symphony Orchestra  Kahchun Wong, conductor  Eric Lu, piano*  PROGRAMME WANG CHENWEI (New work)  CHOPIN Piano Concerto No. 1 in E minor, Op. 11*  BARTÓK Music for Strings, Percussion and Celesta  Accessibility Options: Wheelchair accessible\nGenres: music\nCategory: General\nLanguage: English\nPrice: From $15	CULTURE	VICTORIA THEATRE & CONCERT HALL, 11 EMPRESS PLACE, Singapore 179558	1.28834751225596	103.851583927196	2026-05-01 00:00:00	2026-05-02 00:00:00	https://www.sgculturepass.gov.sg/events/SOT2618-1a?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.402	2026-04-06 08:54:46.744	6	4	Singapore River
308	Lite Jassspotlight202602	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.352	2027-04-03 03:00:21.352	https://www.sgculturepass.gov.sg/events/lite_jassspotlight202602?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.353	2026-04-05 12:29:37.209	6	4	Bishan
9	DBHAJEYX	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-03-04 16:00:00	2026-04-03 15:59:59	https://www.sgculturepass.gov.sg/events/DBHAJEYX?lang=en	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.269	2026-04-05 12:29:37.21	6	4	Bishan
2	Traditional Dance Workshop @ Bugis Community Centre	Learn traditional Malay and Chinese dances from experienced instructors. A great way to appreciate Singapore's cultural heritage.	CULTURE	Bugis Community Centre, 181 Rochor Rd, Singapore 188429	1.3006	103.855	2026-04-01 02:50:24.044	2026-04-01 04:50:24.044	https://www.pa.gov.sg	PUBLISHED	USER_GENERATED	2026-03-28 02:50:24.05	2026-04-05 13:54:34.109	1	\N	Toa Payoh
3	Yoga in the Park @ Bishan-Ang Mo Kio Park	Free yoga sessions every Sunday morning at beautiful Bishan Park. Suitable for beginners. Bring a mat!	WELLNESS	Bishan-Ang Mo Kio Park, Singapore 579759	1.3587	103.8349	2026-04-04 02:50:24.044	2026-04-04 04:20:24.044	\N	PUBLISHED	USER_GENERATED	2026-03-28 02:50:24.052	2026-04-05 13:54:34.11	1	\N	Toa Payoh
4	Pottery Class @ HWCC	Learn the basics of pottery with your community. All materials provided. Limited to 12 participants per session.	ARTS	Hougang Community Club, 35 Hougang Ave 3, Singapore 538840	1.3622	103.8863	2026-04-02 02:50:24.044	2026-04-02 04:50:24.044	https://www.pa.gov.sg	PUBLISHED	USER_GENERATED	2026-03-28 02:50:24.054	2026-04-05 13:54:34.111	1	\N	Toa Payoh
5	Cycling Tour — East Coast Park	Join a group cycling tour along East Coast Park. 15km route with rest stops. Bikes available for rent at the park.	SPORTS	East Coast Park, East Coast Parkway, Singapore 449876	1.3	103.918	2026-04-07 02:50:24.044	2026-04-07 05:50:24.044	\N	PUBLISHED	USER_GENERATED	2026-03-28 02:50:24.055	2026-04-05 13:54:34.113	1	\N	Toa Payoh
6	Japanese Cemetery Park Heritage Walk	Guided heritage trail through Japanese Cemetery Park — one of Singapore's most unique historic sites.	CULTURE	825 Chuan Hoe Ave, Singapore 549853	1.3767	103.8726	2026-03-31 02:50:24.044	2026-03-31 04:50:24.044	https://www.nhb.gov.sg	PUBLISHED	USER_GENERATED	2026-03-28 02:50:24.057	2026-04-05 13:54:34.114	1	\N	Toa Payoh
876	Jazzing Around at The Capitol Jazz Club	Get ready to groove and swing to the smooth sounds of jazz at The Capitol Jazz Club, where the music never stops!	CULTURE	17 Stamford Road, Singapore, 178907, Singapore	1.29349040510675	103.851195907295	2026-04-18 13:00:00	2026-04-18 15:30:00	https://www.eventbrite.sg/e/jazzing-around-at-the-capitol-jazz-club-tickets-1984753479084?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-05 15:03:01.397	2026-04-06 06:54:10.875	6	5	Museum
852	Guitar Courses Free Trial Lessons @ Thomson Plaza	Choose your trial lessons for guitar or ukulele courses. Learn with expert teachers using Yamaha Music Foundation materials!	CULTURE	301 Upper Thomson Road, #03-24, Singapore, Singapore 574408, Singapore	1.35466902496424	103.830919782333	2026-04-10 12:00:00	2026-04-10 12:30:00	https://www.eventbrite.sg/e/guitar-courses-free-trial-lessons-thomson-plaza-tickets-1985909594055	CANCELLED	GOVERNMENT_API	2026-04-05 04:23:51.582	2026-04-06 09:34:55.743	6	5	Bishan
607	Algorithmic Trading and Financial Data Analysis with Python	Explore how to analyze financial data with Python and design, backtest, and deploy your own automated trading system.	CULTURE	Online	1.3521	103.8198	2026-04-09 15:00:00	2026-04-09 16:00:00	https://www.eventbrite.com/e/algorithmic-trading-and-financial-data-analysis-with-python-tickets-858399364607	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:18.662	2026-04-05 15:03:01.264	6	5	Bishan
161	Strangely Familiar《熟悉的陌生》by T.H.E Dance Company (SG)	An evolving presence enters the space – neither fully human nor entirely machine. In Strangely Familiar, five dance artists encounter this shifting digital being, moving at the threshold between instinct and invention.  Rooted in T.H.E’s HollowBody methodology, the work centres the body as a living site of listening, adaptation, and alertness to what it cannot fully grasp. As physical and virtual forces share the same terrain and an otherworldly ecosystem reveals itself, the encounter becomes a mirror – inviting reflection on coexistence, healing, and how the futures we imagine may depend on our capacity to live with what we create.  Directed and choreographed by T.H.E's Founding Artistic Director Kuik Swee Boon, Strangely Familiar brings together collaborators across Asia and beyond. The work is co-commissioned by Asia+ Festival (Hong Kong) and SIFA, with additional support from the William and Lena Lim Trust.  This programme is part of the Singapore International Festival of Arts (SI	CULTURE	VICTORIA THEATRE, 9 EMPRESS PLACE, Singapore 179556	1.28837880986783	103.85164931096	2026-05-22 00:00:00	2026-05-24 00:00:00	https://www.sgculturepass.gov.sg/events/SIFA2610?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.5	2026-04-06 08:54:46.827	6	4	Singapore River
807	SingaiVizha 2026	Derived from Singai (Singapore) and Vizha (festival), Singaivizha is a reimagined Thiruvizha for the new generation.	CULTURE	28 China Street, Singapore, 049570, Singapore	1.28342176477307	103.848088025981	2026-07-11 00:00:00	2027-04-04 18:25:18.871	https://www.eventbrite.com/e/singaivizha-2026-tickets-1981987450819	CANCELLED	GOVERNMENT_API	2026-04-04 18:25:18.871	2026-04-06 09:34:55.744	6	5	Singapore River
528	FM: Bedroom Cuts (90s–00s Hip-Hop & R&B on Turntables)	An intimate vinyl session of 90s–00s Hip-Hop &amp; R&B with FM. No hype, no chaos—just warmth, grooves, and throwback vibes.	CULTURE	2 Havelock Road, ##02-11, Singapore, 059763, Singapore	1.28715061616661	103.845153736863	2026-04-18 13:00:00	2026-04-18 15:30:00	https://www.eventbrite.sg/e/fm-bedroom-cuts-90s00s-hip-hop-rb-on-turntables-tickets-1984288313762	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.395	2026-04-06 09:34:55.702	6	5	Singapore River
701	International Girls Choir on Show	Join the International Girls Choir for an evening of song and dance, featuring uplifting classics and cultural songs.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-07 18:45:00	2026-04-07 19:15:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/international-girls-choir-on-show	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.466	2026-04-06 12:02:15.488	6	8	Singapore River
828	Pop Guitar Courses (Aged 12 & Above) @ Plaza Singapura	68 Orchard Road\nDate: Wed Apr 08 2026\nTime: 08:00 am\nVenue: Yamaha Music School - Plaza Singapura BranchSingapore, SingaporeMultiple dates	CULTURE	Yamaha Music School - Plaza Singapura BranchSingapore, SingaporeMultiple dates	1.3521	103.8198	2026-04-08 00:00:00	2027-04-05 02:36:09.996	https://www.eventbrite.sg/e/pop-guitar-courses-aged-12-above-plaza-singapura-tickets-1986318412843	CANCELLED	GOVERNMENT_API	2026-04-05 02:36:09.997	2026-04-05 12:29:37.212	6	5	Bishan
529	Earth, Wind & Fire Experience by Al McKay: Live in Singapore 2026	Get ready to groove and feel the rhythm with the Earth, Wind & Fire Experience by Al Mckay - a night of soulful tunes you won't want to miss	CULTURE	17 Stamford Road, Singapore, 178907, Singapore	1.29351046701453	103.851232144819	2026-05-28 12:00:00	2026-05-28 14:00:00	https://www.eventbrite.sg/e/earth-wind-fire-experience-by-al-mckay-live-in-singapore-2026-tickets-1983329737635	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.399	2026-04-06 09:34:55.699	6	5	Museum
702	An Evening of Poetic Masterworks	Experience classical masterworks with piano, voice, violin, and cello, featuring prizewinning young musicians performing alongside accomplished teachers in a vibrant, expressive programme.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-08 18:45:00	2026-04-08 19:15:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/an-evening-of-poetic-masterworks	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.474	2026-04-06 12:02:15.49	6	8	Singapore River
591	Singapore River Postcard Sketching Excursion [G (Children aged 12)]	Slow down. Sketch with purpose. Connect through heritage.Discover the stories of the Singapore River through the act of sketching. In this immersive outdoor workshop, you’ll capture iconic landmarks like Fullerton Hotel, Asian Civilisations Museum, Victoria Theatre, and the National Gallery — not just as scenes, but as living heritage.Led by a professional artist-educator chankerk, Bell etc, this session uses sketching as a mindful way to explore art, history, and place. With just ink and watercolour pencils, you’ll learn simple techniques to express mood, detail, and atmosphere — all on hand-crafted postcards.Duration: 4 hours. 830am-1130am(1 hour break in between)artist:participants ratio 1:12Materials set provided.* Waterproof ink pen* Watercolour pencil 12’s set* 5 blank postcards* TissueWhat You’ll Learn:* The heritage stories behind the sites* How to frame a scenic sketch* Fun and intuitive sketching techniques* How to express mood, atmosphere, and detail in postcard formatSpots 	CULTURE	ASIAN CIVILISATIONS MUSEUM, 1 EMPRESS PLACE, Singapore 179555	1.28744096369537	103.851375139631	2025-09-01 00:00:00	2026-04-26 00:00:00	https://www.sgculturepass.gov.sg/events/lite_singapOriverpostcardsketching1?lang=en	CANCELLED	GOVERNMENT_API	2026-04-04 07:10:32.717	2026-04-06 06:51:25.757	6	4	Singapore River
422	Lite Blendofcultures2025	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.7	2027-04-03 03:00:21.7	https://www.sgculturepass.gov.sg/events/lite_blendofcultures2025?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.701	2026-04-05 12:29:37.218	6	4	Bishan
806	Coffee Painting Workshop	71 Ayer Rajah Crescent	CULTURE	Online	1.3521	103.8198	2026-04-05 00:00:00	2026-04-05 08:00:00	https://www.eventbrite.sg/e/coffee-painting-workshop-tickets-1985188620604	CANCELLED	GOVERNMENT_API	2026-04-04 18:25:18.861	2026-04-05 12:29:37.219	6	5	Bishan
419	SWF25R03	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.686	2027-04-03 03:00:21.686	https://www.sgculturepass.gov.sg/events/SWF25R03?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.686	2026-04-05 12:29:37.22	6	4	Bishan
808	Cat cafe date +social dinner buffet night	Chill with cute cats and tasty bites at our cozy cafe date + fun social dinner night!	CULTURE	14 Smith Street, Singapore, 058928, Singapore	1.28219639602551	103.844644021925	2026-04-05 11:00:00	2026-04-05 13:30:00	https://www.eventbrite.com/e/cat-cafe-date-social-dinner-buffet-night-tickets-1985882003531	CANCELLED	GOVERNMENT_API	2026-04-04 18:25:18.873	2026-04-06 06:54:10.868	6	5	Outram
853	Solid Ground x Behind The Green Door present AMY DABBS [Dabbs Traxx]	97 Duxton Road	CULTURE	97 Duxton Road, Singapore, 089541, Singapore	1.27948383850036	103.843217252412	2026-04-11 12:00:00	2026-04-11 20:00:00	https://www.eventbrite.sg/e/solid-ground-x-behind-the-green-door-present-amy-dabbs-dabbs-traxx-tickets-1985788232058	CANCELLED	GOVERNMENT_API	2026-04-05 04:23:51.586	2026-04-05 12:34:33.14	6	5	Outram
532	World Ageing Festival 2026 - 15 April 2026 (Open to over 50s)	Register for FREE! Age actively, stay relevant, and explore the Active Ageing Seminar & 17th Ageing Asia Innovation Exhibition	CULTURE	10 Bayfront Avenue, Singapore, 018956, Singapore	1.28239713771706	103.85840539166	2026-04-15 00:00:00	2026-04-15 09:00:00	https://www.eventbrite.sg/e/world-ageing-festival-2026-15-april-2026-open-to-over-50s-tickets-1768137680399	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.41	2026-04-06 09:34:55.696	6	5	Downtown Core
813	Gabriel Hoe Solo Piano Concert	Gabriel Hoe presents his first solo concert, featuring music that has shaped his career.	CULTURE	Esplanade Recital Studio	1.2898	103.8553	2026-05-16 17:00:00	2026-05-16 19:00:00	https://www.esplanade.com/whats-on/2026/gabriel-hoe-solo-piano-concert	PUBLISHED	GOVERNMENT_API	2026-04-04 18:25:30.056	2026-04-06 12:02:15.605	6	8	Singapore River
531	Strategy & Stock Picks | Investment Symposium 2026	Expert insights and strategic stock recommendations across 7 key markets!	CULTURE	1 Raffles Boulevard, Singapore, 039593, Singapore	1.29350132535558	103.857307495824	2026-04-11 04:00:00	2026-04-11 11:00:00	https://www.eventbrite.sg/e/strategy-stock-picks-investment-symposium-2026-tickets-1984749029776	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.406	2026-04-06 09:34:55.701	6	5	Rochor
830	90mins Insect Farm Tour: From Food Waste to Wonder!	Date: Sun Apr 05 2026\nTime: 08:00 am\nVenue: 15 Tuas Ave 18ASingaporeSunday, Apr 5 from 10 am to 11:30 am	CULTURE	15 Tuas Ave 18ASingaporeSunday, Apr 5 from 10 am to 11:30 am	1.3521	103.8198	2026-04-05 00:00:00	2027-04-05 02:36:10.039	https://www.eventbrite.sg/e/90mins-insect-farm-tour-from-food-waste-to-wonder-tickets-1985262181627	CANCELLED	GOVERNMENT_API	2026-04-05 02:36:10.04	2026-04-05 12:29:37.225	6	5	Bishan
832	Pop Guitar Courses (Aged 12 & Above) @ Plaza Singapura	68 Orchard Road\nVenue: Yamaha Music School - Plaza Singapura BranchSingapore, SingaporeMultiple dates\nPrice: Check ticket price on event	CULTURE	Yamaha Music School - Plaza Singapura BranchSingapore, SingaporeMultiple dates	1.3521	103.8198	2026-04-05 02:36:10.107	2027-04-05 02:36:10.107	https://www.eventbrite.sg/e/pop-guitar-courses-aged-12-above-plaza-singapura-tickets-1826729720769?aff=ebdssbcitybrowsenightlife	CANCELLED	GOVERNMENT_API	2026-04-05 02:36:10.108	2026-04-05 12:29:37.226	6	5	Bishan
192	Titan Sculptors	Cultural Titans, Sculpting Our Roots    ‘Titan Sculptors’ is the third concert in the SCO “Cultural Titans” concert series, a collaboration between SCO and the Singapore Chinese Cultural Centre. This concert showcases the works of four winners of the Cultural Medallion for Art, namely Ng Eng Teng, Han Sai Por, Chng Seok Tin, and Chong Fah Cheong. These artworks, meeting the compositions of four young composers Wang Chenwei, Phang Kok Jun, Luo Maishuo, and Koh Cheng Jin, become a brand-new creation that marries Chinese music and sculptures. Together, the two media embody the beauty of Singapore, our home, and also pay tribute to all the amazing artists who have contributed to the unique culture of Singapore!\nGenres: music\nCategory: General\nLanguage: Mandarin, English\nPrice: From $20	CULTURE	SINGAPORE CONFERENCE HALL, 7 SHENTON WAY, Singapore 068810	1.2761652753995	103.849029594227	2026-06-06 00:00:00	2026-06-06 00:00:00	https://www.sgculturepass.gov.sg/events/titan0626?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.545	2026-04-06 08:54:46.869	6	4	Downtown Core
700	A Date with Young Musicians	Discover the versatility of the guitar through well-loved classics in a lively showcase performed by students and musicians from Guitar Emerge.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-06 18:45:00	2026-04-06 19:15:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/a-date-with-young-musicians	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.46	2026-04-06 12:02:15.476	6	8	Singapore River
307	Lite Vacdigitalart3	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.349	2027-04-03 03:00:21.349	https://www.sgculturepass.gov.sg/events/lite_vacdigitalart3?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.35	2026-04-05 12:29:37.227	6	4	Bishan
525	PMTTNN26	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-04 03:04:13.319	2027-04-04 03:04:13.319	https://www.sgculturepass.gov.sg/events/PMTTNN26?lang=en	CANCELLED	GOVERNMENT_API	2026-04-04 03:04:13.32	2026-04-05 12:29:37.228	6	4	Bishan
524	Woven0326	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-04 03:04:13.049	2027-04-04 03:04:13.049	https://www.sgculturepass.gov.sg/events/woven0326?lang=en	CANCELLED	GOVERNMENT_API	2026-04-04 03:04:13.049	2026-04-05 12:29:37.229	6	4	Bishan
812	An Evening Soirée with Quatuor Elmire	Quatuor Elmire closes their adventure-filled day in Singapore with an Evening Soirée with the closest donors and supporters.	CULTURE	Esplanade Recital Studio	1.2898	103.8553	2026-05-14 20:00:00	2026-05-14 21:00:00	https://www.esplanade.com/whats-on/2026/an-evening-soiree-with-quatuor-elmire	PUBLISHED	GOVERNMENT_API	2026-04-04 18:25:30.051	2026-04-06 12:02:15.603	6	8	Singapore River
533	Singapore Yachting Festival 2026	Your voyage begins here, at the Singapore Yachting Festival. Held at the award-winning ONE°15 Marina Sentosa Cove Singapore.	CULTURE	#01-01, 11 Cove Drive, Sentosa Cove, Singapore, 098497, Singapore	1.24617153910712	103.839527192034	2026-04-23 07:00:00	2026-04-26 12:00:00	https://www.eventbrite.sg/e/singapore-yachting-festival-2026-tickets-1980046031983	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.414	2026-04-06 09:34:55.725	6	5	Straits View
831	ARTISAN KOMBUCHA MEETS ART WORKSHOP	Artisanal kombucha meets art—paint your own bottle and brew your blend in one creative, value-packed workshop experience.	CULTURE	5 Simei Lane, Singapore, 528710, Singapore	1.3521	103.8198	2026-04-12 06:00:00	2026-04-12 08:00:00	https://www.eventbrite.sg/e/artisan-kombucha-meets-art-workshop-tickets-1986185135206	CANCELLED	GOVERNMENT_API	2026-04-05 02:36:10.061	2026-04-05 12:29:37.231	6	5	Bishan
829	Alchemy Crystal Bowls Practitioner Training Course Level 1	2B Stanley Street\nDate: Sun Apr 05 2026\nTime: 08:00 am\nVenue: SPACE2BSingaporeMultiple dates	CULTURE	SPACE2BSingaporeMultiple dates	1.3521	103.8198	2026-04-05 00:00:00	2027-04-05 02:36:10.035	https://www.eventbrite.sg/e/alchemy-crystal-bowls-practitioner-training-course-level-1-tickets-1978115536820	CANCELLED	GOVERNMENT_API	2026-04-05 02:36:10.035	2026-04-05 12:29:37.222	6	5	Bishan
811	3D Printing Crash Course	A hands-on 3D printing workshop to learn design, materials, and real-world workflows—from idea to finished object.	CULTURE	19 Jalan Kilang Barat, #04-06, Singapore, 159361, Singapore	1.28482357783381	103.809125825159	2026-09-26 02:00:00	2026-09-26 04:00:00	https://www.eventbrite.sg/e/3d-printing-crash-course-tickets-1981070687756?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-04 18:25:18.914	2026-04-05 12:29:37.231	6	5	Queenstown
810	Party Singapore - Bespoke Pub Crawl	Let's hit up the coolest speakeasy pubs with Party Singapore on our personalized pub crawl - it's gonna be epic!	CULTURE	44A Prinsep Street, Singapore, 188674, Singapore	1.29953466307853	103.849728550018	2026-04-17 11:00:00	2026-04-17 15:00:00	https://www.eventbrite.com/e/party-singapore-bespoke-pub-crawl-tickets-729657363817	CANCELLED	GOVERNMENT_API	2026-04-04 18:25:18.88	2026-04-05 15:03:01.268	6	5	Museum
809	Chocolate Mint Cake	.	CULTURE	767 Upper Serangoon Road, #02-11 Spazio@Kovan, Singapore, 534635, Singapore	1.35469895424795	103.878329825749	2026-04-12 06:00:00	2026-04-12 10:30:00	https://www.eventbrite.sg/e/chocolate-mint-cake-tickets-1985132743474	CANCELLED	GOVERNMENT_API	2026-04-04 18:25:18.877	2026-04-05 15:03:01.27	6	5	Hougang
527	Polka Dots & Mungbeans by Kimberley Quartet	2 Bukit Manis Rd\nDate: Sat Apr 04 2026\nTime: 08:00 am\nVenue: Maduro, Sofitel Singapore SentosaSingaporeSaturday, Apr 4 from 8:30 pm to 11:30 pm	CULTURE	Maduro, Sofitel Singapore SentosaSingaporeSaturday, Apr 4 from 8:30 pm to 11:30 pm	1.3521	103.8198	2026-04-04 00:00:00	2027-04-04 03:07:25.391	https://www.eventbrite.sg/e/polka-dots-mungbeans-by-kimberley-quartet-tickets-1986079674771	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.392	2026-04-05 12:29:37.189	6	5	Bishan
540	Abishek Wants To Enjoy Life- A Comedy Special Live Singapore	1 Marina Boulevard\nDate: Sat Apr 04 2026\nTime: 08:00 am\nVenue: Stephen Riady Auditorium @NTUCSingaporeSaturday, Apr 4 from 7 pm to 8:30 pm	CULTURE	Stephen Riady Auditorium @NTUCSingaporeSaturday, Apr 4 from 7 pm to 8:30 pm	1.3521	103.8198	2026-04-04 00:00:00	2027-04-04 03:07:25.437	https://www.eventbrite.com.au/e/abishek-wants-to-enjoy-life-a-comedy-special-live-singapore-tickets-1980441451694	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.438	2026-04-05 12:29:37.234	6	5	Bishan
814	Nanyang Junior College Choir	Join the Nanyang Junior College Choir as they present a diverse programme of choral works, blending different styles, languages and traditions.	CULTURE	Esplanade Concert Hall	1.2898	103.8553	2026-05-18 19:30:00	2026-05-18 20:30:00	https://www.esplanade.com/whats-on/festivals-and-series/series/limelight/2026/nanyang-junior-college-choir	PUBLISHED	GOVERNMENT_API	2026-04-04 18:25:30.06	2026-04-06 12:02:15.606	6	8	Singapore River
536	WIM - Live in Singapore	WIM (of HYBS) brings his breezy indie-pop and city pop grooves to SG for an unforgettable live experience!	CULTURE	17 Stamford Road, Singapore, 178907, Singapore	1.29349040510675	103.851195907295	2026-05-24 11:00:00	2026-05-24 14:00:00	https://www.eventbrite.sg/e/wim-live-in-singapore-tickets-1986200124038	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.424	2026-04-06 09:34:55.737	6	5	Museum
833	Alchemy Crystal Bowls Practitioner Training Course Level 1	2B Stanley Street\nVenue: SPACE2BSingaporeMultiple dates\nPrice: Check ticket price on event	CULTURE	SPACE2BSingaporeMultiple dates	1.3521	103.8198	2026-04-05 02:36:10.111	2027-04-05 02:36:10.111	https://www.eventbrite.sg/e/alchemy-crystal-bowls-practitioner-training-course-level-1-tickets-811249417847?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-05 02:36:10.112	2026-04-05 12:29:37.237	6	5	Bishan
791	Peroveta – Prophet Songs	Be awashed in waves of powerful voices as a Papuan choir sings of prophets and apostles.	CULTURE	Esplanade Concert Hall (2 May), Esplanade Concourse (3 May)	1.2898	103.8553	2026-05-02 18:00:00	2026-05-02 18:45:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/peroveta-prophet-songs	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.103	2026-04-06 12:02:15.589	6	8	Singapore River
8	Novus 2026	Founded in 2025, Opus Piano Ensemble was created by Ong Zhuohao and Daphne Lee with the shared goal of building a warm, supportive community for musicians. As Singapore’s first independent piano ensemble, Opus hopes to give local artists more chances to perform and grow, while adding to the vibrancy of our local music scene. The ensemble focuses on collaborative music-making, such as piano duets, multi-piano works, and pieces with other instruments. We aim to present concerts in professional venues so that local musicians can express their music to audiences.“Novus,” which means new beginnings, marks the start of Opus Piano Ensemble’s journey. This debut concert is the result of our vision to create a platform where musicians can come together, rehearse, learn from one another, and share performances with the public. This concert also serves as an opportunity for homegrown musicians to perform in a professional concert setting. We invite you to join us and enjoy an evening of music pre	CULTURE	Singapore	1.3521	103.8198	2026-03-31 16:00:00	2026-04-01 15:59:59	https://www.sgculturepass.gov.sg/events/lite_novus2026	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.267	2026-04-05 12:29:37.206	6	4	Bishan
792	Zafin: Dance and Devotion	Weave devotion into every step through the joyous footwork of zafin, whose radiant rhythms guide the faithful closer to God.	CULTURE	DBS Foundation Outdoor Theatre at Esplanade	1.2898	103.8553	2026-05-02 19:45:00	2026-05-02 21:00:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/zafin-dance-and-devotion	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.111	2026-04-06 12:02:15.59	6	8	Singapore River
793	The Sacred Voices of Corsica	Hear the voices of Corsican paghjella’s polyphonic harmonies—ancient and luminous, sacred and untamed, soaring heavenwards.	CULTURE	Esplanade Concourse (2 May, night finale), Esplanade Concert Hall (3 May)	1.2898	103.8553	2026-05-02 22:15:00	2026-05-02 23:15:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/the-sacred-voices-of-corsica	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.119	2026-04-06 12:02:15.591	6	8	Singapore River
788	The Art of Chant: Shabad Chowki Parampara	Experience the meditative flow of shabad chowki parampara, where sacred song bridges Sikh heritage with modern kirtan expression.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-05-02 16:00:00	2026-05-02 16:30:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/the-art-of-chant-shabad-chowki-parampara	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.082	2026-04-06 12:02:15.586	6	8	Singapore River
196	Cloth-Paste Painting: Preserving Stories Through Fabric Art	Cloth-Paste Painting is a 1.5 hours hands-on workshop introducing participants to a traditional folk art technique rooted in Chinese decorative practices. Historically, layered fabric artworks depicted daily life, folk tales and auspicious symbols, and were commonly found in homes and community spaces in early Singapore.  Participants will explore the cultural significance, materials, and methods of cloth-paste painting before creating their own fabric artworks. Through guided practice, they will experience how stories and traditions were preserved through tactile craft.  Brought to you by Trendsen Cultural Enterprise. Use your $100 SG Culture Pass credits for this workshop.  Note: The workshop will be conducted either at Arts Resource Hub @ 42 Waterloo Street or a classroom at Waterloo Centre. Both locations are located within 3 mins walk from Bras Basah MRT Station Exit E and 5 mins walk from Bencoolen MRT Station Exit B. Participants will receive an email with the exact location at 	CULTURE	42 WATERLOO STREET, Singapore 187951	1.29839675246549	103.850923236615	2026-03-20 00:00:00	2026-06-07 00:00:00	https://www.sgculturepass.gov.sg/events/633383?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.551	2026-04-06 08:54:46.875	6	4	Museum
534	Business IT Architecture Conference 2026	1 Marina Boulevard\nDate: Fri Apr 24 2026\nTime: 08:00 am\nVenue: NTUC CentreSingapore, SingaporeFriday, Apr 24 from 9:30 am to 4 pm	CULTURE	NTUC CentreSingapore, SingaporeFriday, Apr 24 from 9:30 am to 4 pm	1.3521	103.8198	2026-04-24 00:00:00	2027-04-04 03:07:25.417	https://www.eventbrite.sg/e/business-it-architecture-conference-2026-tickets-1985976954532	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.418	2026-04-05 12:29:37.234	6	5	Bishan
790	Talk: Masquerade Ceremonies of The Gambia	Walk within the rhythm of The Gambia’s masked guardian and uncover the rituals and reverence carried its dance.	CULTURE	Esplanade Recital Studio	1.2898	103.8553	2026-05-02 17:00:00	2026-05-02 18:00:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/talk-masquerade-ceremonies-of-the-gambia	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.095	2026-04-06 12:02:15.588	6	8	Singapore River
789	Workshop: Music of Manipur	A focused journey into the sacred music traditions of Manipur highlighting the instruments and songs shaped by centuries of ritual artistry.	CULTURE	Esplanade Black Room	1.2898	103.8553	2026-05-02 16:00:00	2026-05-02 17:00:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/workshop-music-of-manipur	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.088	2026-04-06 12:02:15.587	6	8	Singapore River
295	Grady's Growth Tales: Stories That Shape	Grady's Growth Tales introduces preschoolers and lower primary students to the power of stories while building essential life skills. Using Singapore-authored Grady’s First Day At School, this literary arts programme develops communication abilities, emotional intelligence, and creative thinking through engaging, age-appropriate literary arts activities.  In this nurturing one-hour workshop, preschoolers and parents embark on literary journeys that foster both personal and social development. Children explore emotions, practice communication, and build confidence through interactive storytelling – read-aloud drama, dramatic play, and creative expression—all inspired by Grady Bear's relatable adventures.\nPrice: 50\nLanguage: English\nCategories: family-friendly\nKeywords: theatre	CULTURE	Singapore	1.3521	103.8198	2025-09-07 16:00:00	2026-12-12 15:59:59	https://www.sgculturepass.gov.sg/events/TPIGGT25	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.697	2026-04-05 12:29:37.242	6	4	Bishan
300	Peranakan Heritage Immersive Experience in Joo Chiat (如切娘惹文化深度体验)	Step into the vibrant heart of Singapore’s heritage with the Peranakan Heritage Immersive Experience in Joo Chiat. This journey takes you through the colorful, historic streets of one of the city’s most photogenic districts to uncover the soul of Baba-Nyonya culture. From storytelling in a century-old mansion to hands-on kitchen traditions, you will discover the warmth and beauty of this unique community.    Get ready to roll up your sleeves and learn from a third-generation master at an 81-year-old family kitchen, where you will make your own Popiah skin and Kueh Pie Tee. Explore a stunning 1928 Peranakan shophouse museum filled with artifacts and conclude your day with a delightful traditional afternoon tea. It is a flavorful and memorable half-day adventure that perfectly blends history, culinary art, and local charm.\nPrice: 100\nLanguage: English, Mandarin\nCategories: family-friendly, senior-friendly\nKeywords: heritage	CULTURE	Singapore	1.3521	103.8198	2026-03-20 16:00:00	2026-12-31 15:59:59	https://www.sgculturepass.gov.sg/events/pfxalmchx	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.704	2026-04-05 12:29:37.243	6	4	Bishan
20	Traversing 《乐 · 无 · 界》	Traversing opens Ding Yi Music Company’s 2026/27 season with a bold statement of artistic direction—one that embraces music without borders. Conceived as a journey across cultures and traditions, the concert brings together diverse musical languages from East and West, reimagined through the sound-world of a contemporary Chinese chamber ensemble.   Led by Chief Artistic Mentor Tsung Yeh in his annual concert with Ding Yi, the programme foregrounds borderless collaboration between composers, soloists, and ensemble. Pianist Ning An—Third Prize Winner of the 1999 Queen Elisabeth Competition and First Prize Winner of the 2000 National Chopin Piano Competition—joins the ensemble in “Youth” Piano Concerto by Liu Shikun, a work imbued with youthful spirit and expressive vitality. Other highlights include A Celtic Fantasy by Cultural Medallion recipient Eric Watson and Tang Moonlit Fragrance by Koh Cheng Jin. The programme also features a Hungarian Rhapsody showcasing the virtuosic flair of Di	CULTURE	VICTORIA CONCERT HALL, 11 EMPRESS PLACE, Singapore 179558	1.28833992689454	103.851652282501	2026-04-11 00:00:00	2026-04-11 00:00:00	https://www.sgculturepass.gov.sg/events/traversing0426?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.287	2026-04-06 08:54:46.634	6	4	Singapore River
541	Vows n' Vibes	76 Telok Ayer Street\nDate: Sat Apr 04 2026\nTime: 08:00 am\nVenue: 76 Telok Ayer St, #01 02SingaporeSaturday, Apr 4 at 11:00 to Sunday, Apr 5 at 18:00	CULTURE	76 Telok Ayer St, #01 02SingaporeSaturday, Apr 4 at 11:00 to Sunday, Apr 5 at 18:00	1.3521	103.8198	2026-04-04 00:00:00	2027-04-04 03:07:25.44	https://www.eventbrite.sg/e/vows-n-vibes-tickets-1983928293933	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.44	2026-04-05 12:29:37.241	6	5	Bishan
542	The Eros Salon: Why Smart, Successful Women Still Struggle in Love	90 Robertson Quay\nDate: Sat Apr 04 2026\nTime: 08:00 am\nVenue: M Social Hotel SingaporeSingaporeSaturday, Apr 4 from 5 pm to 8 pm	CULTURE	M Social Hotel SingaporeSingaporeSaturday, Apr 4 from 5 pm to 8 pm	1.3521	103.8198	2026-04-04 00:00:00	2027-04-04 03:07:25.443	https://www.eventbrite.sg/e/the-eros-salon-why-smart-successful-women-still-struggle-in-love-tickets-1984368150556	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.443	2026-04-05 12:29:37.243	6	5	Bishan
48	Lao Jiu: The Musical	Set in 1980s Singapore, Lao Jiu: The Musical follows an exceptionally gifted boy — the ninth child and only son in a family of daughters.   A prestigious scholarship lies within reach, yet Lao Jiu’s heart longs for the rich world of traditional Chinese hand puppetry. With his family’s hopes resting on him, Lao Jiu faces an impossible choice: pursue a path of stability and security, or dedicate himself to the life of an artist.  Adapted from the late theatre doyen Kuo Pao Kun’s beloved play, Lao Jiu: The Musical is one of Singapore’s most celebrated original musicals, with multiple sold-out runs and numerous accolades.  Award-winning director Kuo Jian Hong (Partial Eclipse of the Heart, If There’re Seasons…) revisits this landmark production, uniting a dynamic mix of original cast members and fresh new talent. Featuring evocative music and lyrics by Mandopop luminaries Eric Ng and Xiaohan, this heart-warming musical brings together stirring songs, energetic choreography, and a captivati	CULTURE	NATIONAL LIBRARY BOARD (NLB), 100 VICTORIA STREET, Singapore 188064	1.29767938089181	103.854356828828	2026-04-02 00:00:00	2026-04-19 00:00:00	https://www.sgculturepass.gov.sg/events/LJTM2026?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.327	2026-04-06 08:54:46.681	6	4	Rochor
798	Kumpo Meets Lila Drums	In rhythmic dialogue, Lila Drums joins the Berending Kumpo Association to weave sound into ceremony, movement into invocation.	CULTURE	DBS Foundation Outdoor Theatre at Esplanade	1.2898	103.8553	2026-05-03 20:15:00	2026-05-03 20:45:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/kumpo-meets-lila-drums	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.161	2026-04-06 12:02:15.595	6	8	Singapore River
545	Easter Sunday Breakfast & Guided Tour	1 Dorset Road\nDate: Sun Apr 05 2026\nTime: 08:00 am\nVenue: Agape Baptist ChurchSingaporeSunday, Apr 5 from 9 am to 11:30 am	CULTURE	Agape Baptist ChurchSingaporeSunday, Apr 5 from 9 am to 11:30 am	1.3521	103.8198	2026-04-05 00:00:00	2027-04-04 03:07:25.452	https://www.eventbrite.sg/e/easter-sunday-breakfast-guided-tour-tickets-1984116857933	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.452	2026-04-05 12:29:37.245	6	5	Bishan
28	Esplanade Presents Limelight 2026 Ang Mo Kio Secondary School Concert Band	The Ang Mo Kio Secondary School Concert Band’s Limelight concert will present a rich musical journey across cultures and genres, spanning American folk traditions, iconic musical theatre, and Asian musical heritage. From the sweeping landscapes of Blue Ridge Saga and the dramatic highlights of Les Misérables and The Phantom of the Opera, to contemporary works such as Bright Future Ahead and Dancin’ Megahits, the concert showcases both tradition and modern energy. The evening also celebrates Asian influences through Variations on a Korean Folk Song and Xin Yao Medley.   Bringing the arts to communities in need through Limelight  Half of the ticket proceeds will go toward supporting Esplanade’s community engagement programmes which bring the arts to at-risk youth, the elderly, people with special needs and other underserved communities.  Accessibility options: Relaxed performance\nGenres: music, family-friendly, accessibility-friendly\nCategory: TBA\nLanguage: English\nAccessibility: Relaxed	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-04-13 00:00:00	2026-04-13 00:00:00	https://www.sgculturepass.gov.sg/events/donaamkss0426?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.299	2026-04-06 08:54:46.649	6	4	Singapore River
817	Tech In Terping	By Daleena Ewbank	CULTURE	Online	1.3521	103.8198	2026-04-11 17:00:00	2026-04-11 20:30:00	https://www.eventbrite.com/e/tech-in-terping-tickets-1980904301089	CANCELLED	GOVERNMENT_API	2026-04-05 01:46:01.109	2026-04-05 15:03:01.273	6	5	Bishan
294	The Garden Gnomes	Creative movement is an integral part of drama. Movement and Mime reinforce non-verbal communications skills. This playful narrative provides an engaging context for students to practice mime skills where they work together as garden gnomes to transform the garden.\nPrice: 50\nLanguage: English\nCategories: family-friendly\nKeywords: theatre	CULTURE	Singapore	1.3521	103.8198	2025-09-07 16:00:00	2026-12-10 15:59:59	https://www.sgculturepass.gov.sg/events/TPIGG025	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.696	2026-04-05 12:29:37.247	6	4	Bishan
599	Elusive—A Double Bill by T.H.E Dance Company	A pattern repeats. A vibration travels. Something begins to return.  Elusive brings together two distinctive choreographic voices— Panzetti/Ticconi (Italy/Germany) and Art Project BORA (South Korea)—in new creations made with the dance artists of T.H.E Dance Company. Each work unfolds from a precise line of inquiry, revealing different ways the body can hold memory, sensation, and time.  Following their 2024 collaboration with the company, Panzetti/Ticconi return with                 , inspired by the mechanics of the music box. Meticulous patterns revolve and gather force as cycles slip and falter—what happens when what reassures begins to destabilise?  In   :    , Art Project BORA creates with T.H.E’s main company for the first time. Mourning travels through bodies as vibration—felt, heard, and borne. Sensations once lost begin to stir again.  Elusive is presented by T.H.E Dance Company as part of cont·act Dance Festival in collaboration with Esplanade – Theatres on the Bay. The even	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-06-19 00:00:00	2026-06-21 00:00:00	https://www.sgculturepass.gov.sg/events/ELSVE026?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-04 07:10:32.945	2026-04-06 08:54:46.888	6	4	Singapore River
546	In Ac-chord: Sonatas for Cello & Piano	YST pianists and cellists join faculty in Beethoven, Schubert, Brahms and more—celebrating collaboration, artistry, and excellence.	CULTURE	3 Conservatory Drive, Singapore, Singapore 117376, Singapore	1.30217247368966	103.772946870156	2026-04-10 11:30:00	2027-04-04 03:07:25.454	https://www.eventbrite.sg/e/in-ac-chord-sonatas-for-cello-piano-tickets-1978958486104	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.455	2026-04-06 09:34:55.715	6	5	Clementi
299	Wheel Throwing Pottery Experience in Singapore	Step away from the digital world and immerse yourself in the calming art of ceramics at this 2-hour wheel-throwing workshop in Singapore. Located in a bright, sun-drenched ground-floor studio in Ubi, this experience offers a creative sanctuary designed to help you relax and find inspiration. You will work with premium speckled clay from the USA, known for its beautiful handmade aesthetic and unique texture.  Under the gentle guidance of expert instructors, you will master the hypnotic rhythm of the potter's wheel as you learn to center, pull, and shape raw clay into your very own vessels. This session is more than just a class; it is a moving meditation that fosters a deep sense of accomplishment and a new respect for artisanal craft. By the end of the workshop, you will have created two unique handmade pots to call your own.  Accessibility options: Touch/tactile experience\nPrice: 196\nLanguage: English\nAccessibility: Touch/tactile experience\nCategories: accessibility-friendly\nKeywords:	CULTURE	Singapore	1.3521	103.8198	2026-03-22 16:00:00	2026-12-31 15:59:59	https://www.sgculturepass.gov.sg/events/pj2po3d9k	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.703	2026-04-05 12:29:37.242	6	4	Bishan
544	SG Chill & Connect Social CBD Meetup on 5 Apr (Sun) | Religion Theme	Are you tired of the same old routine in SG? Looking for a fun and relaxed way to meet new people?	CULTURE	38 Margaret Drive, Singapore, 141038, Singapore	1.29773598434542	103.804319690649	2026-04-05 07:30:00	2026-04-05 10:00:00	https://www.eventbrite.sg/e/sg-chill-connect-social-cbd-meetup-on-5-apr-sun-religion-theme-tickets-1984295698851	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.449	2026-04-05 12:29:37.244	6	5	Queenstown
547	This Is the Day	490 Upper Bukit Timah Road\nDate: Sun Apr 12 2026\nTime: 08:00 am\nVenue: Trinity Theological College Chapel (Level 4)SingaporeSunday, Apr 12 from 5:30 pm to 6:30 pm	CULTURE	Trinity Theological College Chapel (Level 4)SingaporeSunday, Apr 12 from 5:30 pm to 6:30 pm	1.3521	103.8198	2026-04-12 00:00:00	2027-04-04 03:07:25.457	https://www.eventbrite.sg/e/this-is-the-day-tickets-1982340268105	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.457	2026-04-05 12:29:37.245	6	5	Bishan
16	Forever Young - Veronica's Birthday Celebration	Come celebrate Veronica's birthday and also to commemorate her career spanning well over 6 decades!  Veronica will be singing unforgettable hits by Connie Francis, The Carpenters, Petula Clark and many more! This performance is not to be missed.  Accessibility options: Wheelchair accessible\nGenres: music, senior-friendly, accessibility-friendly\nCategory: General\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $35	CULTURE	1 SARKIES ROAD, Singapore 258130	1.31425501905539	103.836931082749	2026-04-09 00:00:00	2026-04-09 00:00:00	https://www.sgculturepass.gov.sg/events/VERONICA?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.281	2026-04-06 08:54:46.627	6	4	Newton
556	SGCHILLS Mid-Month Social Drinking 2026 | 16 Apr Earth Day	Join us for a relaxed night of drinks, laughter, and meeting new friends!	CULTURE	3 Temasek Boulevard, #01-505, Singapore, 038983, Singapore	1.29485990186642	103.860333693777	2026-04-16 11:00:00	2026-04-16 13:00:00	https://www.eventbrite.sg/e/sgchills-mid-month-social-drinking-2026-16-apr-earth-day-tickets-1985662496981	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.481	2026-04-06 06:54:10.863	6	5	Rochor
557	Wine & Cheese Fair	Sip, snack and chill at our Wine & Cheese Fair! Try over 70 wine labels & assorted artisanal cheeses from around the world.	CULTURE	36 Swiss Club Road, Singapore, 288139, Singapore	1.34323098690167	103.791573590849	2026-04-17 10:30:00	2026-04-17 13:30:00	https://www.eventbrite.sg/e/wine-cheese-fair-tickets-1983593671067	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.483	2026-04-06 09:34:55.709	6	5	Bukit Timah
559	Swiss red wine Masterclass with frm. Head sommelier Les Amis (3* Michelin)	Discover red wines from Swiss grape varieties such as Gamaret but also from more traditional Pinot Noir	CULTURE	36 Swiss Club Road, Singapore, 288139, Singapore	1.34323098690167	103.791573590849	2026-05-05 10:00:00	2026-05-05 11:30:00	https://www.eventbrite.sg/e/swiss-red-wine-masterclass-with-frm-head-sommelier-les-amis-3-michelin-tickets-1982944067084	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.487	2026-04-06 09:34:55.722	6	5	Bukit Timah
549	The Awakenings Ensemble @ The Jazz Loft	“Tales from the Orient — A Musical Journey from Istanbul to Pakistan”, featuring The Awakenings Ensemble at The Jazz Loft!	CULTURE	11 Bali Lane, Level 3, Singapore, Singapore 189848, Singapore	1.30063100774606	103.85894459936	2026-04-18 11:45:00	2026-04-18 14:15:00	https://www.eventbrite.sg/e/the-awakenings-ensemble-the-jazz-loft-tickets-1983924664076	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.462	2026-04-06 09:34:55.719	6	5	Rochor
606	UNSW Singapore Open Day 2026	581 Orchard Road\nDate: Sat Apr 18 2026\nTime: 08:00 am\nVenue: voco Orchard Singapore, an IHG HotelSingaporeSaturday, Apr 18 from 11 am to 2 pm	CULTURE	voco Orchard Singapore, an IHG HotelSingaporeSaturday, Apr 18 from 11 am to 2 pm	1.3521	103.8198	2026-04-18 00:00:00	2027-04-04 07:13:18.65	https://www.eventbrite.com.au/e/unsw-singapore-open-day-2026-tickets-1984594414317	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:18.651	2026-04-05 12:29:37.255	6	5	Bishan
551	Miko Guitar Ensemble • Singapore 10th Anniversary Concert	After ten years, Miko Guitar returns to the Singapore stage, inviting you to share in this moment of excitement and growth!	CULTURE	1 Marina Boulevard, ##07-01, Singapore, 018989, Singapore	1.28225513828498	103.852615142196	2026-05-03 07:00:00	2026-05-03 09:00:00	https://www.eventbrite.com/e/miko-guitar-ensemble-singapore-10th-anniversary-concert-tickets-1980629324627	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.468	2026-04-06 09:34:55.721	6	5	Downtown Core
552	Higher Sundays Invites Sundown Bass	Higher Sundays Invites Sundown Bass	CULTURE	64 Boat Quay, #04-00, Singapore, 049852, Singapore	1.28764022233879	103.849223277189	2026-04-05 08:00:00	2026-04-05 13:00:00	https://www.eventbrite.sg/e/higher-sundays-invites-sundown-bass-tickets-1985287347900	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.47	2026-04-05 12:29:37.256	6	5	Singapore River
560	Join Biggest Community | Investors Founders | Singapore | Online	Are you an Investor or a Founder? Raising funds &amp; want to build connections with others? Yes? This community is for you!	CULTURE	Singapore, Singapore, Singapore 018956, Singapore	1.28239713771706	103.85840539166	2026-04-09 11:00:00	2026-04-09 12:00:00	https://www.eventbrite.com/e/join-biggest-community-investors-founders-singapore-online-tickets-1975080088713	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.49	2026-04-06 09:34:55.733	6	5	Downtown Core
605	Rewind x Back to the 2000s	Tell your friend, tell you neighbours, your favourite 90s / 2000s RnB party is back! New location, same good times! Tickes available now.	CULTURE	6 Eu Tong Sen Street, #01-09, Singapore, 059817, Singapore	1.2888737988701	103.846797382693	2026-04-17 14:00:00	2026-04-17 19:00:00	https://www.eventbrite.sg/e/rewind-x-back-to-the-2000s-tickets-1985566580091	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:18.634	2026-04-05 12:34:33.125	6	5	Singapore River
555	Women's Social Dinner @ BrewGrillz (Bugis St)	Hang out with wonderful women with chill vibes, good eats, and awesome conversations at BrewGrillz Bugis St!	CULTURE	163 Rochor Road, Singapore, 188438, Singapore	1.30090252607461	103.855262679246	2026-04-14 11:00:00	2026-04-14 13:00:00	https://www.eventbrite.sg/e/womens-social-dinner-brewgrillz-bugis-st-tickets-1986378523636	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.478	2026-04-06 09:34:55.735	6	5	Rochor
554	Traditional Teochew Cuisine	767 Upper Serangoon Road, #02-11 Spazio@Kovan\nDate: Sat Apr 11 2026\nTime: 08:00 am\nVenue: Spazio @ KovanSingaporeMultiple dates	CULTURE	Spazio @ KovanSingaporeMultiple dates	1.3521	103.8198	2026-04-11 00:00:00	2027-04-04 03:07:25.475	https://www.eventbrite.sg/e/traditional-teochew-cuisine-tickets-1984740195352	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.476	2026-04-05 12:29:37.252	6	5	Bishan
553	Vintage Cocktail Crafting - Learn Mixology in a 1920s Speakeasy	Learn how to craft vintage-inspired cocktails, enjoy a premium canapé menu and bring home your very own MIXOLOGY KIT, all-inclusive!	CULTURE	51B Circular Road, Singapore, 049406, Singapore	1.28589369195685	103.849640360852	2026-04-06 04:30:00	2026-04-06 06:00:00	https://www.eventbrite.sg/e/vintage-cocktail-crafting-learn-mixology-in-a-1920s-speakeasy-tickets-1979948381909	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.473	2026-04-06 07:36:42.548	6	5	Singapore River
558	SpiceOdyssey™	Join us as we present SpiceOdyssey™ - a captivating journey that unveils the wonders of natural spices found in diverse global cuisines.	CULTURE	28 Tai Seng Street, Level 5, Singapore, 534106, Singapore	1.33490426150258	103.889498663727	2026-04-25 07:00:00	2026-04-25 08:30:00	https://www.eventbrite.sg/e/spiceodysseytm-tickets-1983598553671	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.485	2026-04-06 09:34:55.716	6	5	Geylang
550	Come and Sing Day with Bob Chilcott	Join us for a fun in-person day singing with Bob Chilcott—perfect for all vocal enthusiasts!	CULTURE	95 Portsdown Road, Singapore, 139299, Singapore	1.29689050866223	103.791991580309	2026-04-25 01:30:00	2026-04-25 08:30:00	https://www.eventbrite.sg/e/come-and-sing-day-with-bob-chilcott-tickets-1981390566522	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.465	2026-04-06 09:34:55.738	6	5	Queenstown
55	Slow Down with Calligraphy - Fine Script	Slow down and savour the tactile experience of of putting ink to paper. Enjoy the meditative process of writing again through journalling and calligraphy. A time to take your mind off things and let your hands create.  With the increasing exposure to screen time, calligraphy is wonderful way to disconnect with technology and reconnect with ourselves by being present.  The workshop starts with a short session of gratitude journalling. Reflection and writing provides an outlet for processing what is within, bringing clarity and new perspectives.  There will be lots of hands-on practice and structured step-by-step guidance. Taught in a relaxed manner, this workshop is a wonderful way to reconnect with your soul and with others in real time. You will take home a small framed memento of your hand-written word.  Accessibility Options: Calm spaces\nGenres: visualArts, family-friendly, senior-friendly, accessibility-friendly\nCategory: General\nLanguage: English\nAccessibility: Calm spaces\nPrice: 	CULTURE	PROSPER HOUSE, 101 LORONG 23 GEYLANG, Singapore 388399	1.31758851413648	103.880871615078	2026-01-25 00:00:00	2026-04-24 00:00:00	https://www.sgculturepass.gov.sg/events/prhudcbiu?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.337	2026-04-06 08:54:46.69	6	4	Geylang
564	Navigating the POEMS Trading Platform Suite with Market Depth	Discover the power of the POEMS (Phillip's Online Electronic Mart System) trading platform suite, designed to empower traders and investors.	CULTURE	930 Yishun Avenue 2 Northpoint City South Wing, #02-168, Singapore, 769098, Singapore	1.42969848626288	103.835776491468	2026-04-18 02:00:00	2026-04-18 03:00:00	https://www.eventbrite.sg/e/navigating-the-poems-trading-platform-suite-with-market-depth-tickets-1983934257771	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.499	2026-04-06 06:54:10.86	6	5	Yishun
59	【爱的天地】刘家昌纪念演唱会	【爱的天地】刘家昌新加坡纪念音乐会台 2 湾音乐大师刘家昌留下无数经典作品，首首动听难忘！汇集了新加坡，台湾和马来西亚的众多歌手将献唱他的作品，向一代大师致敬！曲目包括【一帘幽梦】【秋诗篇篇】【爱的路上千万里】【云河】【烟雨斜阳】等  Accessibility options: Wheelchair accessible\nGenres: music, family-friendly, senior-friendly, accessibility-friendly, couple-friendly\nCategory: TBA\nLanguage: Mandarin\nAccessibility: Wheelchair accessible\nPrice: From $50	CULTURE	HOME TEAM SCIENCE AND TECHNOLOGY AGENCY (HTX), 1 STARS AVENUE, Singapore 138507	1.29590891610673	103.792311644301	2026-04-25 00:00:00	2026-04-25 00:00:00	https://www.sgculturepass.gov.sg/events/concert0426?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.343	2026-04-06 08:54:46.698	6	4	Queenstown
563	MRMW APAC 2026 - Market Research & Insights Summit	MRMW APAC 2026 will be in Singapore on April 14&15, 2026! Join us for cutting-edge case studies and round tables. https://apac.mrmw.net/	CULTURE	16 Ah Hood Road, Singapore, 329982, Singapore	1.32702991607724	103.846490872113	2026-04-14 00:00:00	2026-04-15 10:00:00	https://www.eventbrite.sg/e/mrmw-apac-2026-market-research-insights-summit-tickets-1710830412819	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.497	2026-04-06 09:34:55.718	6	5	Novena
566	[Trading Success w Tom Yuen] Building a Structured Trading Framework	This is the second session in the Money, Method &amp; Mind: The 3 Pillars of Trading Success with Tom Yuen seminar series.	CULTURE	Online	1.3521	103.8198	2026-04-21 11:00:00	2026-04-21 12:30:00	https://www.eventbrite.sg/e/trading-success-w-tom-yuen-building-a-structured-trading-framework-tickets-1982655347516	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.504	2026-04-06 09:34:55.73	6	5	Bishan
568	WELL 2026 Social Sustainability Thematic Summit: Singapore	APAC’s first regional convening that makes social sustainability tangible, investable and operational.	CULTURE	28 Orchard Road, Singapore, 238832, Singapore	1.29906869032036	103.846647830444	2026-04-15 00:30:00	2026-04-15 11:30:00	https://www.eventbrite.com/e/well-2026-social-sustainability-thematic-summit-singapore-tickets-1977376344877	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.508	2026-04-06 09:34:55.708	6	5	Museum
565	Ignite Investment Summit Singapore	Two days of targeted 1-on-1 meetings between CEOs and vetted investors	CULTURE	1 Fullerton Square, Singapore, 049178, Singapore	1.28613061272938	103.853043454038	2026-04-21 00:00:00	2026-04-22 10:00:00	https://www.eventbrite.hk/e/ignite-investment-summit-singapore-tickets-1980606198456	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.502	2026-04-06 09:34:55.738	6	5	Downtown Core
562	Art of Awakening Visual Facilitation Lab - Singapore April 2026	Visual facilitation is the process of identifying, expressing, moving ideas and conversations forward using visual tools, models, and method	CULTURE	Riverside Point, #03-22, 30 Merchant Road, Singapore, Singapore 058282, Singapore	1.2892925052942	103.844167619098	2026-04-10 01:30:00	2026-04-11 09:30:00	https://www.eventbrite.sg/e/art-of-awakening-visual-facilitation-lab-singapore-april-2026-tickets-1982011389420	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.495	2026-04-06 09:34:55.714	6	5	Singapore River
569	FLASH FORWARD 2026 | Menopause, Longevity & Workplace Health Summit — Singapore	Asia's premier summit on menopause, longevity & workplace health. 16 April 2026 | Fairmont Hotel Singapore. Early Bird ends soon.	CULTURE	80 Bras Basah Rd, Singapore, 189560, Singapore	1.29407644483073	103.853331827088	2026-04-16 01:00:00	2026-04-16 10:00:00	https://www.eventbrite.sg/e/flash-forward-2026-menopause-longevity-workplace-health-summit-singapore-tickets-1983591101381	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.511	2026-04-06 09:34:55.717	6	5	Museum
571	Lessons for Life. Cancer Care Conversations.	A Public Forum on Cancer Awareness	CULTURE	7 Raffles Boulevard, Pacific Ballrooms 1, 2 and 3 (Level 1), Singapore, 039595, Singapore	1.29111729179215	103.857758268089	2026-04-18 02:30:00	2026-04-18 08:00:00	https://www.eventbrite.sg/e/lessons-for-life-cancer-care-conversations-tickets-1982753610423	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.515	2026-04-06 09:34:55.726	6	5	Museum
104	HIDDEN: Holland Village	Step into the shadows of Singapore’s iconic **Holland Village** with **HIDDEN**, a self-guided adventure that reveals the buried true stories of the neighbourhood. Guided by the enigmatic & unpredictable Void Deck Cat, you will wander beyond the glossy cafés and bustling nightlife to learn the tales of the disturbed dead, discover the heritage icons that shaped the area, and uncover hidden gems tucked into unexpected corners. The journey mixes history, folklore, and curiosity, bringing out a side of Holland Village that even lifelong locals may not know.\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $29.9	CULTURE	% ARABICA, 44 JALAN MERAH SAGA, Singapore 278116	1.31156943730169	103.796647802546	2025-11-05 00:00:00	2026-05-03 00:00:00	https://www.sgculturepass.gov.sg/events/613683?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.408	2026-04-06 08:54:46.75	6	4	Tanglin
572	Reinforce For Success: Smarter Solutions for Wear and Abfraction	Manage tooth wear and abfraction with short fibre-reinforced composite and G-ænial A’CHORD for strong, natural restorations.	CULTURE	10 Bayfront Avenue, Singapore, 018956, Singapore	1.28239713771706	103.85840539166	2026-04-19 05:30:00	2026-04-19 06:30:00	https://www.eventbrite.sg/e/reinforce-for-success-smarter-solutions-for-wear-and-abfraction-tickets-1981282714935	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.517	2026-04-06 09:34:55.731	6	5	Downtown Core
609	Researching your 20th century ancestors	Discover your ancestors through our family history records.	CULTURE	Online	1.3521	103.8198	2026-04-14 18:30:00	2027-04-04 07:13:18.668	https://www.eventbrite.co.uk/e/researching-your-20th-century-ancestors-tickets-1982962227402	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:18.669	2026-04-06 07:36:42.545	6	5	Bishan
21	Make Your Mark: A Metal Engraving Experience	Discover the joy of turning ordinary metal items into heartfelt keepsakes in this hands-on, beginner-friendly engraving workshop led by two seasoned artists. Suitable for adults, teens, and children aged 7 and up, this 1.5-hour experience is a creative escape from screens and a meaningful way to connect across generations.\nGenres: heritage, visualArts, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $70	CULTURE	42 WATERLOO STREET, Singapore 187951	1.29839675246549	103.850923236615	2025-09-07 00:00:00	2026-04-11 00:00:00	https://www.sgculturepass.gov.sg/events/pc0307ctj?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.289	2026-04-06 08:54:46.636	6	4	Museum
85	One Full-Day Heritage Building Painting Workshop with Master Painter Chankerk	A rare opportunity to learn from one of Singapore’s most respected heritage urban landscape artists.Chankerk is a master painter renowned for his evocative portrayals of Singapore’s disappearing streetscapes. With over 30 years of artistic practice and education, he has held more than 10 solo exhibitions—including a recent show in Italy—and his works are collected by esteemed institutions such as the Urban Redevelopment Authority.Regionally recognised for his bold, impulsive brushstrokes, Chankerk’s paintings capture the rapid flux of modern cities while preserving the spirit of heritage architecture, shophouses, and transitional urban spaces. His scenes are both energetic and poignant, often reflecting the emotional tension between progress and preservation.Beyond the canvas, Chankerk is a pillar of Singapore’s art community. As an educator, mentor, and cultural ambassador, he has shaped how others see and feel urban heritage. Through his workshops and guidance, he has inspired thousa	CULTURE	31 ORCHARD ROAD, Singapore 238888	1.29924132080946	103.844021975499	2025-10-20 00:00:00	2026-04-29 00:00:00	https://www.sgculturepass.gov.sg/events/lite_heritagepainting01?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.38	2026-04-06 08:54:46.727	6	4	Museum
105	Esplanade Presents | Coffee Morning & Afternoon Tea Let It Be Lovely – Timeless Classics from The Beatles & Stevie Wonder by Shak & Bennett	This concert brings together Bennett Bay and Shak’thiya in a stellar collaboration, celebrating classics from luminaries such as The Beatles and Stevie Wonder. Filled with nostalgic favourites including Here Comes the Sun, Sir Duke, Twist and Shout, Superstition, and more, the show invites you to dance, sing and share the joy with those around you. Bring your dancing shoes and perhaps, some tissues. We’ll see you there!  Accessibility options: Wheelchair accessible, Relaxed performance, Audio description\nGenres: music, senior-friendly, accessibility-friendly\nCategory: TBA\nLanguage: English\nAccessibility: Wheelchair accessible, Relaxed performance, Audio description\nPrice: From $21	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-05-04 00:00:00	2026-05-04 00:00:00	https://www.sgculturepass.gov.sg/events/cmat0526?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.409	2026-04-06 08:54:46.751	6	4	Singapore River
573	Lead from Within - A 2-day retreat in Resilience & Self-Mastery	Join Dr Harold &amp; Leanne Robers for a 2-Day Immersive Retreat designed to help individuals do the deep inner work.	CULTURE	1 The Knolls, ., ., .	1.24945446387238	103.824447113771	2026-05-02 01:00:00	2026-05-03 09:00:00	https://www.eventbrite.sg/e/lead-from-within-a-2-day-retreat-in-resilience-self-mastery-tickets-1983054382039	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.52	2026-04-06 09:34:55.712	6	5	Straits View
195	Blow Painting: Tradition with a Breath of Creativity	Experience the joy of art in Blow Painting: Tradition with a Breath of Creativity, a 1.5-hour workshop that connects playful creativity with cultural roots. Participants will explore how blow painting, often seen in schools today, draws inspiration from traditional Chinese ink play and calligraphy warm-ups, where breath and spontaneity reflect inner harmony  Through guided practice, they will learn to channel ink into organic patterns shaped into flowers, trees, or imaginative figures, blending fun with artistic tradition. This workshop is open to all ages and invites participants to create with both freedom and cultural awareness  Brought to you by Trendsen Cultural Enterprise. Use your **$100 SG Culture Pass credits** for this workshop.  Note: The workshop will be conducted either at Arts Resource Hub @ 42 Waterloo Street or a classroom at Waterloo Centre. Both locations are located within 3 mins walk from Bras Basah MRT Station Exit E and 5 mins walk from Bencoolen MRT Station Exit 	CULTURE	Singapore	1.3521	103.8198	2026-01-21 00:00:00	2026-06-06 00:00:00	https://www.sgculturepass.gov.sg/events/600917?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.549	2026-04-06 08:54:46.873	6	4	Bishan
384	GEYLANG UNVEILED: Heritage, Food & Stories Beyond Stereotypes	Geylang: Heritage, Food & Stories Beyond the Red-Light Stereotype  Discover a different side of Geylang in this immersive cultural experience that takes you beyond the district’s common stereotypes and into its rich heritage, vibrant food culture, and living community stories.  From its origins as a rural settlement of Malay kampongs and coconut plantations to its evolution into one of Singapore’s most colourful urban neighbourhoods, Geylang is a place where history, migration, religion, architecture, and food come together in fascinating ways.   This experience invites participants to explore the district through engaging storytelling and an on-site journey through its heritage streets, religious landmarks, shophouses, and beloved food spots.  Perfect for locals, tourists, and culture lovers alike, this exploratory programme offers a deeper appreciation of Geylang’s unique identity and its significance in Singapore’s multicultural story. Participants can look forward to discovering hi	CULTURE	ALJUNIED MRT STATION (EW9), 81 LORONG 25 GEYLANG, Singapore 388310	1.3164326118157	103.882906044385	2026-05-01 00:00:00	2026-06-28 00:00:00	https://www.sgculturepass.gov.sg/events/lite_geylangheritage001?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-03 03:00:21.583	2026-04-06 08:54:46.902	6	4	Geylang
578	Ruslan Bely “IMMIGRACIAS” Live Stand-Up in Singapore	Руслан Белый впервые в Сингапуре с новой программой «IMMIGRACIAS». Остро, умно и по-настоящему смешно.	CULTURE	10 Scotts Road, Singapore, 228211, Singapore	1.30637300291267	103.833257176622	2026-06-08 11:00:00	2027-04-04 03:07:25.531	https://www.eventbrite.sg/e/ruslan-bely-immigracias-live-stand-up-in-singapore-tickets-1979207653370	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.532	2026-04-06 09:34:55.725	6	5	Orchard
575	LOVE AMIDST THE FLAMES OF WAR 《烽火姻缘》	Experience a fiery love story that sparks hope and passion even in the darkest times of war.	CULTURE	Online	1.3521	103.8198	2026-04-10 11:45:00	2026-04-10 14:00:00	https://www.eventbrite.sg/e/love-amidst-the-flames-of-war-tickets-1983509988771	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.526	2026-04-06 09:34:55.719	6	5	Bishan
27	Introduction to Acapella Percussive Tap Dance	Tap dance is one of the most famous dances in the world, but did you know that tap dance is also music? Tap dance can function in the same way that a drum functions and a tap dancer can also be a drummer, but with his feet and tap shoes!\nGenres: music, dance\nCategory: General\nLanguage: English\nPrice: From $25	CULTURE	MIDLAND HOUSE, 112 MIDDLE ROAD, Singapore 188970	1.29907498369995	103.853742833504	2025-09-01 00:00:00	2026-04-12 00:00:00	https://www.sgculturepass.gov.sg/events/pgkl0n6ox?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.297	2026-04-06 08:54:46.647	6	4	Rochor
134	Chinese Shadow Puppetry: Crafting Silhouettes of Storytelling	Explore the ancient art of Chinese shadow puppetry in this 1.5 hours hands-on workshop. Once a popular form of storytelling and entertainment in early Singapore, shadow puppets conveyed folklore, historical tales and moral lessons during festivals and community events.  Participants will learn about its cultural heritage and significance while designing, cutting and assembling their own paper puppets. They will also practice simple animated storytelling, connecting to the visual, musical, and narrative traditions of this craft.  Brought to you by Trendsen Cultural Enterprise.   Use your $100 SG Culture Pass credits for this workshop.  Note: The workshop will be conducted either at Arts Resource Hub @ 42 Waterloo Street or a classroom at Waterloo Centre. Both locations are located within 3 mins walk from Bras Basah MRT Station Exit E and 5 mins walk from Bencoolen MRT Station Exit B. Participants will receive an email with the exact location at least three days before the workshop.  Acc	CULTURE	42 WATERLOO STREET, Singapore 187951	1.29839675246549	103.850923236615	2026-03-20 00:00:00	2026-05-16 00:00:00	https://www.sgculturepass.gov.sg/events/633402?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.459	2026-04-06 08:54:46.784	6	4	Museum
75	Watercolour – Sights of Singapore	Discover the beauty of watercolour painting in this guided workshop by an award winning artist. You’ll learn essential techniques, explore the medium’s unique qualities, and create your first artwork with step-by-step guidance.\nGenres: theatre\nCategory: General\nLanguage: English\nPrice: From $50	CULTURE	414 YISHUN RING ROAD, Singapore 760414	1.42452849741737	103.846595546746	2025-11-11 00:00:00	2026-04-26 00:00:00	https://www.sgculturepass.gov.sg/events/614755?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.366	2026-04-06 08:54:46.718	6	4	Yishun
576	Halwa By Amit Tandon Live Singapore	Halwa, Halwa, A Stand Up Comedy Show by Amit Tandon. He brings out his own take on the aging of a marriage.	CULTURE	30A Kreta Ayer Road, Singapore, 088997, Singapore	1.28131616045062	103.842748881496	2026-05-02 11:00:00	2026-05-02 12:30:00	https://www.eventbrite.com.au/e/halwa-by-amit-tandon-live-singapore-tickets-1981843817207	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.528	2026-04-06 09:34:55.72	6	5	Outram
577	GAURAV KAPOOR LIVE	StandUp Comedian GAURAV KAPOOR performing in SINGAPORE for the first time! This hilarious event is not to be missed. YES, TICKETS ARE IN AUD	CULTURE	30A Kreta Ayer Road, Singapore, 088997, Singapore	1.28131616045062	103.842748881496	2026-06-07 11:00:00	2026-06-07 12:15:00	https://www.eventbrite.sg/e/gaurav-kapoor-live-tickets-1983769678510	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.53	2026-04-06 09:34:55.736	6	5	Outram
581	Sales Ended	68 Geylang Bahru\nVenue: ORA Collective 心語軒SingaporeMultiple dates\nPrice: From $93.31	CULTURE	ORA Collective 心語軒SingaporeMultiple dates	1.3521	103.8198	2026-04-04 03:07:25.537	2027-04-04 03:07:25.537	https://www.eventbrite.sg/e/comprehensive-zi-wei-analysis-annual-luck-forecast-tickets-1985557904141?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.538	2026-04-05 12:29:37.277	6	5	Bishan
81	Caricature Art Workshop	Learn the art of creating caricature with humourous and personality. The workshop will teach the learners the techniques of drawing caricature with confidence and joy. By professional and experienced artist Mr. Paul Lee.\nGenres: visualArts\nCategory: TBA\nLanguage: English\nPrice: From $46	CULTURE	GRAND MERCURE ROXY HOTEL, 50 EAST COAST ROAD, Singapore 428769	1.30335696401522	103.904685504029	2026-02-01 00:00:00	2026-04-27 00:00:00	https://www.sgculturepass.gov.sg/events/lite_caricature00008?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.375	2026-04-06 08:54:46.722	6	4	Marine Parade
91	Peranakan Tiles Clay Accessories Workshop	Peranakan Tiles Clay Accessories WorkshopInspired by the vibrant motifs of Peranakan tiles, this beginner-friendly workshop will show you how to turn clay into unique, wearable art pieces that are full of personality.   What you’ll learn: ▫️Simple floral sculpting techniques ▫️ Fun weaving & texturing methods ▫️ Tricks to create eye-catching outline details ▫️ How to assemble your pieces into ready-to-wear accessories   What you’ll take home: ▫️ 1–2 of your very own handcrafted accessories — choose to make earrings, hair clips, necklaces, bracelets, brooch pins or keychains, all designed by you! (Quantity is dependent on individual's pace)   Come for the crafting, stay for the joy of making something beautiful that you’ll actually love to wear (or gift!).   Drop us an email at sales@theassembly.space for other enquiries.\nGenres: heritage, visualArts\nCategory: TBA\nLanguage: English\nPrice: From $150	CULTURE	SONG LIN BUILDING, 1 SYED ALWI ROAD, Singapore 207628	1.30634552691514	103.858739925463	2025-12-22 00:00:00	2026-04-30 00:00:00	https://www.sgculturepass.gov.sg/events/lite_peranakantiles1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.388	2026-04-06 08:54:46.734	6	4	Rochor
219	Cyanotype: A Botanical Blueprint Workshop	Cyanotype: A Botanical Blueprint Workshop  Discover the magic of art, science, and nature in this hands-on cyanotype workshop! The Botanical Blueprint Workshop introduces participants to the fascinating printing process which dates back to the 1800s. Participants will create stunning Prussian-blue prints by harnessing the power of sunlight, water, and natural materials. At the same time, introducing local artists such as Robert Zhao and Wendy Tsang to spark your creative juice flowing. In this session, participants will: Learn the brief history and science behind the cyanotype process.  Explore the elements of art such as composition, shape, and texture through nature-inspired designs. Collect and arrange botanical specimens (leaves, flowers, stems) onto sensitised paper or fabric. Watch as sunlight transforms their compositions into unique blueprints. Rinse and reveal their very own one-of-a-kind botanical print to take home. This beginner-friendly workshop requires no prior art exper	CULTURE	RUBY INDUSTRIAL COMPLEX, 35 TANNERY ROAD, Singapore 347740	1.32610999426544	103.874966951589	2026-03-11 00:00:00	2026-06-28 00:00:00	https://www.sgculturepass.gov.sg/events/lite_botanicalblueprintws0126?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.585	2026-04-06 08:54:46.903	6	4	Kallang
585	One Family Unbroken: The Musical	Join us for One Family Unbroken: The Musical—a heartwarming live show celebrating love, strength, and unity!	CULTURE	5 Sorby Adams Drive, Singapore, 357691, Singapore	1.33306515740956	103.863576377056	2026-04-10 11:30:00	2026-04-10 13:00:00	https://www.eventbrite.sg/e/one-family-unbroken-the-musical-tickets-1981980190102	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.547	2026-04-06 09:34:55.736	6	5	Toa Payoh
583	Almost full	Join T&E's roundtable discussion at Singapore Maritime Week 2026	CULTURE	1 Raffles Boulevard, Singapore, 039593, Singapore	1.29350132535558	103.857307495824	2026-04-20 01:00:00	2026-04-20 04:00:00	https://www.eventbrite.com/e/maritime-decarbonization-role-of-port-electrification-e-fuels-tickets-1981584206705?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.542	2026-04-06 09:34:55.706	6	5	Rochor
587	Almost full	A unique insight into aviation claims handling	CULTURE	6 Raffles Boulevard, Singapore, 039594, Singapore	1.29185533273026	103.85857808906	2026-05-13 01:00:00	2026-05-15 09:30:00	https://www.eventbrite.sg/e/mclarens-aviation-insurance-training-course-2026-tickets-1736256442759?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.551	2026-04-06 09:34:55.711	6	5	Rochor
586	GinnyJayna [The Tempting Venom] 1st Fan Meeting in Singapore	Qwuirky presents GinnyJayna [The Tempting Venom] 1st Fan Meeting in Singapore - Saturday, 11th April 2026 at GVmax, Vivocity	CULTURE	1 HarbourFront Walk, Singapore, 098585, Singapore	1.26431382492761	103.82207343835	2026-04-11 08:30:00	2026-04-11 12:00:00	https://www.eventbrite.sg/e/ginnyjayna-the-tempting-venom-1st-fan-meeting-in-singapore-tickets-1982106702504	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.549	2026-04-06 09:34:55.74	6	5	Straits View
580	K-Kardio Dance - 10th Year Anniversary Party	Workout like a Kpop star, this time on a bigger scale!! Dance to non-stop Kpop hits, with simplified MTV moves mixed with cardio.	CULTURE	2 Orchard Link, Singapore, 237978, Singapore	1.30101095339562	103.835724109292	2026-08-21 11:00:00	2026-08-21 13:30:00	https://www.eventbrite.com/e/k-kardio-dance-10th-year-anniversary-party-tickets-1984222569118	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.536	2026-04-06 09:34:55.723	6	5	Orchard
579	Salsa & Bachata Experience Weekend	Get ready for an immersive Latin dance weekend filled with workshops, bootcamps, social dancing, and shows!	CULTURE	112 Middle Road, Singapore, 188970, Singapore	1.29907498369995	103.853742833504	2026-07-17 13:00:00	2026-07-19 19:30:00	https://www.eventbrite.com/e/salsa-bachata-experience-weekend-tickets-1979923993964	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.534	2026-04-06 09:34:55.728	6	5	Rochor
582	Sales end soon	Asia's Largest &amp; Most Global Tech, Startup &amp; Digital Investments Event	CULTURE	10 Bayfront Avenue, Singapore, 018956, Singapore	1.28239713771706	103.85840539166	2026-04-08 02:00:00	2026-04-09 09:00:00	https://www.eventbrite.sg/e/gitex-asia-2026-tickets-1356222651459?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.54	2026-04-06 09:34:55.707	6	5	Downtown Core
705	Short Films from Temasek Polytechnic School of Design	Discover short films by graduating students from Temasek Polytechnic School of Design, presenting fresh perspectives and compelling narratives, crafted to resonate with audiences.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-10 18:45:00	2026-04-10 19:15:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/short-films-from-temasek-polytechnic-school-of-design	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.494	2026-04-06 12:02:15.496	6	8	Singapore River
45	Esplanade Presents | Pesta Raya Nusantara in the Kitchen: The Ancient Art Of Herbal Healing (Demo)	Nusantara in the Kitchen: The Ancient Art of Herbal Healing is an interactive workshop centred on jamu, a traditional herbal medicine rooted in Nusantara home practices. Featuring ginger varieties sourced from Siti Flower Power, one of Singapore’s few remaining traditional medicine shops, the programme weaves together storytelling, sensory interaction, and a guided jamu tasting.\nGenres: heritage, family-friendly, senior-friendly, couple-friendly\nCategory: TBA\nLanguage: English\nPrice: From $20	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-04-19 00:00:00	2026-04-19 00:00:00	https://www.sgculturepass.gov.sg/events/nusantaraws0426?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.323	2026-04-06 08:54:46.677	6	4	Singapore River
703	Short Film from Ngee Ann Polytechnic’s School of Film & Media Studies	Discover short narrative and documentary films created by Ngee Ann Polytechnic students, exploring everyday life, relationships, and fresh perspectives.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-09 18:45:00	2026-04-09 19:15:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/short-film-from-ngee-ann-polytechnics-school-of-film-and-media-studies	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.48	2026-04-06 12:02:15.492	6	8	Singapore River
598	Moonlit Lovers of the Durian Grove 月光下的榴梿恋人 Cultural Extravaganza 华彩	“Moonlit Lovers of the Durian Grove” is an original laughter-filled musical comedy that weaves together frontstage and backstage antics in a play within a play.  It features a group of passionate amateur performers writing and staging a forbidden love story set in durian plantations and featuring feuding families, a mysterious ghost, a magical spirit and an outrageous wedding. Through an endless string of twists and turns, the performers gradually discover their purpose, learn to compromise, and deliver an unexpectedly moving and successful performance on stage.  This performance is co-presented with Hao Hao as part of Cultural Extravaganza 2026.   Please visit singaporen.sg/ce for more information.  Accessibility options: Wheelchair accessible\nGenres: theatre, music, family-friendly, senior-friendly, accessibility-friendly, couple-friendly\nCategory: General\nLanguage: Mandarin\nAccessibility: Wheelchair accessible\nPrice: From $38	CULTURE	SINGAPORE CHINESE CULTURAL CENTRE, 1 STRAITS BOULEVARD, Singapore 018906	1.27582919242099	103.849576388626	2026-06-05 00:00:00	2026-06-07 00:00:00	https://www.sgculturepass.gov.sg/events/ce2026d?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-04 07:10:32.926	2026-04-06 08:54:46.874	6	4	Downtown Core
187	Messy Morning for the Little Ones	Come make a beautiful mess with us!  Inspired by artworks from our National Collection, Messy Morning invites little ones to explore colours, textures and shapes through open-ended sensory, messy play. Each session encourages children and grown-ups to work together and co-create freely, be curious and experience the joyful process of building confidence in art. Join us as we make space for little hands in making happy discoveries.  Accessibility options: Wheelchair accessible, Calm spaces\nGenres: visualArts, family-friendly, accessibility-friendly\nCategory: General\nLanguage: English\nAccessibility: Wheelchair accessible, Calm spaces\nPrice: From $20	CULTURE	FORMER CITY HALL, 1 SAINT ANDREW'S ROAD, Singapore 178957	1.29075150227868	103.85176884833	2026-06-02 00:00:00	2026-06-02 00:00:00	https://www.sgculturepass.gov.sg/events/321424?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.538	2026-04-06 08:54:46.864	6	4	Singapore River
224	Brushes of Heritage: Peranakan Tile & Shophouse Painting Workshop	An immersive 2-in-1 workshop that invites participants to explore the rich tapestry of Singapore's Peranakan culture through the art of painting. Participants will engage in hands-on sessions to paint their own Majolica-inspired tile and iconic shophouse facades, guided by experienced artist. Through this creative journey, attendees will gain a deeper understanding of the historical and cultural significance of Peranakan motifs and architecture, fostering a personal connection to Singapore's multicultural heritage\nGenres: heritage, senior-friendly, couple-friendly\nCategory: General\nLanguage: English\nPrice: From $100	CULTURE	283 JOO CHIAT ROAD, Singapore 427537	1.31010196968724	103.902111041008	2026-03-21 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/619840?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.592	2026-04-06 08:54:46.913	6	4	Marine Parade
228	Weaving Heritage Together: The Art of Ketupat Weaving	Uncover the intricate beauty of Malay culture at the Weaving Heritage Together workshop in the heart of Singapore. This 90-minute immersive experience introduces you to the traditional art of ketupat weaving, a powerful symbol of heritage and communal life. Perfect for beginners and families, the session blends historical storytelling with hands-on creativity in a warm, welcoming environment.  Master the techniques required to craft both Ketupat Satay and Ketupat Raya under the patient guidance of expert instructors. You will learn about the deep symbolism behind these woven treasures while practicing mindfulness and patience through every fold. Best of all, you get to take home your very own hand-woven creation as a meaningful souvenir of your cultural journey.\nGenres: heritage, visualArts, senior-friendly, couple-friendly\nCategory: General\nLanguage: English, Malay\nPrice: From $50	CULTURE	264 WATERLOO STREET, Singapore 180264	1.29900941828595	103.852284903161	2026-03-11 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/pc4k8j0om?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.598	2026-04-06 08:54:46.918	6	4	Museum
704	SSO Gala: Shostakovich with Leonidas Kavakos & Hannu Lintu	An all-Shostakovich concert - Violin Concerto 1 and Leningrad Symphony	CULTURE	Esplanade Concert Hall	1.2898	103.8553	2026-04-09 19:30:00	2026-04-09 22:00:00	https://www.esplanade.com/whats-on/2025/sso-gala-shostakovich-with-leonidas-kavakos-and-hannu-lintu	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.487	2026-04-06 12:02:15.493	6	8	Singapore River
614	Taro Red Bean Layered Cake	.	CULTURE	767 Upper Serangoon Road, #02-11 Spazio@Kovan, Singapore, 534635, Singapore	1.35469895424795	103.878329825749	2026-04-12 01:00:00	2026-04-12 05:00:00	https://www.eventbrite.sg/e/taro-red-bean-layered-cake-tickets-1984745295607	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:18.72	2026-04-06 09:34:55.734	6	5	Hougang
172	Mini Tingkat Painting Workshop	In this 2-hour hands-on painting workshop, you can create your own decorated mini tingkat containers! The session includes painting instructions using acrylics and markers, allowing participants to create personalised tingkat art pieces while connecting with local cultural traditions. All materials will be provided, including the tingkat. Suitable for all ages.  Accessibility options: Wheelchair accessible\nGenres: heritage, visualArts, family-friendly, senior-friendly, accessibility-friendly\nCategory: TBA\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $46	CULTURE	SCAPE, 2 ORCHARD LINK, Singapore 237978	1.30101095339562	103.835724109292	2026-02-07 00:00:00	2026-05-28 00:00:00	https://www.sgculturepass.gov.sg/events/lite_minitingkatpainting1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.516	2026-04-06 08:54:46.84	6	4	Orchard
584	Almost full	Deep Time Walk is a transformative journey through 4.6bn years of Earth history via a 4.6km guided walk at Mount Faber.	CULTURE	Mount Faber Road, Singapore, 99209, Singapore	1.27036805401918	103.824711941688	2026-04-25 00:00:00	2026-04-25 03:30:00	https://www.eventbrite.sg/e/deep-time-walk-mount-faber-discover-the-planets-ecological-history-tickets-1979836119128?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.544	2026-04-06 09:34:55.727	6	5	Bukit Merah
96	Papermaking Workshop	Programme Outline: Steps to Papermaking Workshop  Discarded shredded paper are first blended into paper pulp (using discarded off-cuts) It is then poured into a tray of water where we use a papermaking tools to create a new paper from the paper pulp Lastly, transfer it onto a piece of cloth and leave it to dry. The trainers will assist you closely in teaching you how to make handcrafted paper from the paper pulp.  Accessibility Options: Wheelchair accessible\nGenres: visualArts\nCategory: General\nLanguage: English\nPrice: From $38	CULTURE	BEDOK INDUSTRIAL PARK E, 3011 BEDOK INDUSTRIAL PARK E, Singapore 489977	1.33616471412871	103.949682328085	2025-09-01 00:00:00	2026-04-30 00:00:00	https://www.sgculturepass.gov.sg/events/574799?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.395	2026-04-06 08:54:46.74	6	4	Tampines
613	Ao Yun & Shangri-La: An Immersive Fine Wine Experience	A rare tasting of Chinese fine wine shaped by altitude, culture, and the story that led LVMH to Ao Yun	CULTURE	4 Duxton Hl, Singapore, singapore, 089590, singapore	1.27940201719447	103.842941052893	2026-04-11 06:00:00	2026-04-11 08:00:00	https://www.eventbrite.sg/e/ao-yun-shangri-la-an-immersive-fine-wine-experience-tickets-1985997004502	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:18.716	2026-04-05 15:03:01.263	6	5	Outram
98	Family Day-Out @ Kampong Glam	Gather your loved ones for a leisurely, fun-filled stroll through one of Singapore’s most vibrant precincts. A sensory adventure designed for curious minds of all ages. Our guided tour includes a light-hearted treasure hunt and activities designed specially for the kids. It’s a good blend of education and enjoyment—ideal for families with young children from ages 7 to 12.\nGenres: heritage, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $68	CULTURE	ANDAZ SINGAPORE, 5 FRASER STREET, Singapore 189354	1.29915739776463	103.858020324447	2026-02-02 00:00:00	2026-05-01 00:00:00	https://www.sgculturepass.gov.sg/events/paefv25gd?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.399	2026-04-06 08:54:46.742	6	4	Rochor
543	NTU Jazz & Blues Presents: Hourglass XII "Do you swing that way?"	Jazz and Blues is back this year with the 12th installation of Hourglass. Swing by to catch the rhythms before the sand runs out!	CULTURE	50 Nanyang Avenue, Singapore, Singapore 639798, Singapore	1.34382260860561	103.682773793248	2026-04-05 11:30:00	2026-04-05 13:30:00	https://www.eventbrite.sg/e/ntu-jazz-blues-presents-hourglass-xii-do-you-swing-that-way-tickets-1982670995319	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.446	2026-04-05 15:03:01.266	6	5	Boon Lay
530	ADEX BIG BLUE LEGACY (SINGAPORE OCEAN WEEK) 2026	Get ready to dive into the depths of ocean conservation and sustainability at the 32nd edition of ADEX in Singapore!	CULTURE	1 Raffles Boulevard, Singapore, 039593, Singapore	1.29350132535558	103.857307495824	2026-04-10 02:00:00	2026-04-12 11:00:00	https://www.eventbrite.sg/e/adex-big-blue-legacy-singapore-ocean-week-2026-tickets-1343395083859	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.403	2026-04-06 09:34:55.704	6	5	Rochor
548	Geordie Greep - Live in Singapore (R18)	Avant-rock maestro, Geordie Greep, will be making his highly requested Singapore debut	CULTURE	2 Orchard Link, Singapore, 237978, Singapore	1.30101095339562	103.835724109292	2026-04-13 11:30:00	2027-04-04 03:07:25.459	https://www.eventbrite.sg/e/geordie-greep-live-in-singapore-r18-tickets-1983819419286	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.46	2026-04-06 09:34:55.724	6	5	Orchard
301	Peranakan Walkways Tour	Step into the vibrant world of Singapore’s Peranakan community on this immersive 4-hour walking tour through the historic Katong and Joo Chiat districts. Discover how British, Chinese, and Malay influences merged to create a unique cultural tapestry that thrives amidst the city's modern landscape. From stunning heritage architecture to artfully hidden murals, you will experience the soul of a neighborhood that has beautifully stood the test of time.    Marvel at the iconic, pastel-colored Koon Seng shophouses and explore the elegance of a traditional Peranakan Mansion. Your journey includes stops at legendary culinary institutions where you can savor authentic flavors like Katong laksa and traditional Nyonya kueh. Whether you are trying on a beautiful kebaya or exploring old police stations, this tour offers a deep and flavorful dive into local heritage.\nPrice: 155\nLanguage: English, Mandarin\nCategories: family-friendly, senior-friendly\nKeywords: heritage	CULTURE	Singapore	1.3521	103.8198	2026-03-17 16:00:00	2026-12-31 15:59:59	https://www.sgculturepass.gov.sg/events/pg8q9k64t	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.706	2026-04-05 12:29:37.276	6	4	Bishan
185	Singapore River Cruise + City Night Walking Tour	This guided tour will share the stories behind local landmarks such as the Esplanade and Helix Bridge, while also taking a scenic river cruise from Clarke Quay to Clifford Pier.\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $70	CULTURE	CLARKE QUAY MRT STATION, 10 EU TONG SEN STREET, Singapore 059815	1.28745211415803	103.846119192727	2025-09-01 00:00:00	2026-05-31 00:00:00	https://www.sgculturepass.gov.sg/events/507364?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.535	2026-04-06 08:54:46.862	6	4	Singapore River
894	ULAM KITCHEN SOCIAL	Ulam specialists Nigel and Melvin are back at Druggists to smash your Sunday lunch tea & dinner next Sun 12 April! Don't miss out!	CULTURE	119 Tyrwhitt Road, Singapore, 207547, Singapore	1.31116177824428	103.859678661351	2026-04-12 05:00:00	2026-04-12 12:00:00	https://www.eventbrite.sg/e/ulam-kitchen-social-tickets-1986756350727	CANCELLED	GOVERNMENT_API	2026-04-06 08:57:29.176	2026-04-06 09:34:55.749	6	5	Rochor
615	Chip Wine Club - Session 5	An Easter-ish edition in collaboration with Temple Cellars, hosted by Sunday Service	CULTURE	73 Sophia Road, Singapore, 228155, Singapore	1.30174494435913	103.847868505121	2026-04-12 05:00:00	2026-04-12 09:00:00	https://www.eventbrite.sg/e/chip-wine-club-session-5-tickets-1985145231827	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:18.723	2026-04-05 12:29:37.294	6	5	Museum
461	Teochew Tea Appreciation at LimCha Teahouse	Step into the world of Teochew Gongfu tea with this guided 2-hour appreciation experience at LimCha Teahouse  Discover the art and heritage behind traditional tea culture as you taste premium Phoenix Mountain Dancong teas, including rare spring harvest selections. Learn about tea brewing techniques, etiquette, and the stories behind each aroma in a calm, immersive setting inspired by heritage traditions.  This experience is perfect for beginners, travellers, and tea lovers looking for a meaningful cultural activity in Singapore. At the end of the session, receive a curated tea door gift and Dancong tea cookies to continue your journey at home. Guests may also choose to add on a travel teaware kit, allowing you to enjoy authentic tea moments wherever you go.\nGenres: heritage, family-friendly, senior-friendly, couple-friendly\nCategory: General\nLanguage: English\nPrice: From $85	CULTURE	93 EAST COAST ROAD, Singapore 428792	1.30563040601982	103.904090883392	2026-04-01 00:00:00	2026-05-02 00:00:00	https://www.sgculturepass.gov.sg/events/673833?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-03 03:00:21.794	2026-04-06 08:54:46.747	6	4	Marine Parade
194	Easy Seal Carving: A Modern Take on Tradition	Discover the heritage of Chinese seal carving in Easy Seal Carving: A Modern Take on Tradition, a 1.5-hour workshop that reimagines this revered artform for today. Once practised by scholars and artists in Singapore’s early communities, seals were personal emblems of identity, artistry, and legacy.  Note: The workshop will be conducted either at Arts Resource Hub @ 42 Waterloo Street or a classroom at Waterloo Centre. Both locations are located within 3 mins walk from Bras Basah MRT Station Exit E and 5 mins walk from Bencoolen MRT Station Exit B. Participants will receive an email with the exact location at least three days before the workshop.\nGenres: heritage, visualArts\nCategory: General\nLanguage: English, Mandarin\nPrice: From $48	CULTURE	42 WATERLOO STREET, Singapore 187951	1.29839675246549	103.850923236615	2026-01-30 00:00:00	2026-06-06 00:00:00	https://www.sgculturepass.gov.sg/events/600927?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.548	2026-04-06 08:54:46.872	6	4	Museum
815	Online Nihilism, Real World Violence	What Frontline Professionals Need to KnowThis workshop equips U.S.-based practitioners with the knowledge and tools to recognize and address the emerging threat of online nihilistic violence networks such as 764 and the Com. These loosely organized groups exploit gaming platforms, social media, and chat forums to groom and recruit teens and minors, often using coercion, sextortion, and encouragement of self-harm and violence. Participants will learn how to recognize warning signs, understand pathways into these networks, and intervene with individuals who are at risk or already involved. The training emphasizes treatment and management strategies, including family engagement, addressing vulnerabilities such as suicidality and eating disorders, and working with mandatory or court-ordered clients. The workshop is designed for mental and behavioral health professionals, law enforcement, educators, and members of the legal system, and all practitioners committed to preventing targeted viol	CULTURE	Online eventWednesday, Apr 8 from 12 am to 1:30 am GMT+8	1.3521	103.8198	2026-04-07 00:00:00	2027-04-05 01:46:01.099	https://www.eventbrite.com/e/online-nihilism-real-world-violence-tickets-1981872809925	CANCELLED	GOVERNMENT_API	2026-04-05 01:46:01.1	2026-04-05 12:29:37.278	6	5	Bishan
561	Deep Human Leadership	A transformative 2-day leadership journey where you'll take a deep dive into self-awareness, self-mastery, and mastering people skills.	CULTURE	583 Orchard Road, Singapore, Singapore 238884, Singapore	1.30619579912712	103.828509016327	2026-04-10 01:00:00	2026-04-11 09:00:00	https://www.eventbrite.sg/e/deep-human-leadership-tickets-1980533346554	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.493	2026-04-06 09:34:55.713	6	5	Orchard
567	[ViA Atlas] How To Catapult Your Investments In This Volatile Market 2026	In the midst of geopolitical tensions and A.I. disruption, discover how smart investors are adapting and thriving using ViA Atlas.	CULTURE	1 Marina Boulevard Level 8, Singapore, Singapore 018989, Singapore	1.28225513828498	103.852615142196	2026-04-25 00:30:00	2026-04-25 05:00:00	https://www.eventbrite.sg/e/via-atlas-how-to-catapult-your-investments-in-this-volatile-market-2026-tickets-1982868826036	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.506	2026-04-06 09:34:55.729	6	5	Downtown Core
570	Protect Your Smile for Life	A free educational public forum designed to help you keep your teeth and gums healthy at every stage of life.	CULTURE	10 Bayfront Avenue, Singapore, 018956, Singapore	1.28239713771706	103.85840539166	2026-04-17 02:00:00	2026-04-17 05:00:00	https://www.eventbrite.sg/e/protect-your-smile-for-life-tickets-1982646340576	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.513	2026-04-06 09:34:55.733	6	5	Downtown Core
896	Earth Wind Fire Experience By Al Mckay Live In Singapore 2026	Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).	CULTURE	Singapore	1.3521	103.8198	2026-04-06 09:34:55.756	2027-04-06 09:34:55.756	https://www.eventbrite.sg/e/earth-wind-fire-experience-by-al-mckay-live-in-singapore-2026-tickets-1983329737635?aff=ebdssbcitybrowsenightlife	PUBLISHED	GOVERNMENT_API	2026-04-06 09:34:55.756	2026-04-06 12:02:02.933	6	5	Bishan
897	The End Of Inefficient Workflows Insights In Implementing Ai Workflows	Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).	CULTURE	Singapore	1.3521	103.8198	2026-04-06 09:34:55.757	2027-04-06 09:34:55.757	https://www.eventbrite.sg/e/the-end-of-inefficient-workflows-insights-in-implementing-ai-workflows-tickets-1985777547099?aff=ebdssbcitybrowse	PUBLISHED	GOVERNMENT_API	2026-04-06 09:34:55.758	2026-04-06 12:02:02.935	6	5	Bishan
898	Adex Big Blue Legacy Singapore Ocean Week 2026	Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).	CULTURE	Singapore	1.3521	103.8198	2026-04-06 09:34:55.758	2027-04-06 09:34:55.758	https://www.eventbrite.sg/e/adex-big-blue-legacy-singapore-ocean-week-2026-tickets-1343395083859?aff=ebdssbcitybrowse	PUBLISHED	GOVERNMENT_API	2026-04-06 09:34:55.759	2026-04-06 12:02:02.937	6	5	Bishan
899	Strategy Stock Picks Investment Symposium 2026	Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).	CULTURE	Singapore	1.3521	103.8198	2026-04-06 09:34:55.76	2027-04-06 09:34:55.76	https://www.eventbrite.sg/e/strategy-stock-picks-investment-symposium-2026-tickets-1984749029776?aff=ebdssbcitybrowse	PUBLISHED	GOVERNMENT_API	2026-04-06 09:34:55.76	2026-04-06 12:02:02.94	6	5	Bishan
900	Otaket 2026 Jumpstart	Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).	CULTURE	Singapore	1.3521	103.8198	2026-04-06 09:34:55.761	2027-04-06 09:34:55.761	https://www.eventbrite.com/e/otaket-2026-jumpstart-tickets-1983777800804?aff=ebdssbcitybrowse	PUBLISHED	GOVERNMENT_API	2026-04-06 09:34:55.761	2026-04-06 12:02:02.943	6	5	Bishan
901	World Ageing Festival 2026 15 April 2026 Open To Over 50s	Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).	CULTURE	Singapore	1.3521	103.8198	2026-04-06 09:34:55.762	2027-04-06 09:34:55.762	https://www.eventbrite.sg/e/world-ageing-festival-2026-15-april-2026-open-to-over-50s-tickets-1768137680399?aff=ebdssbcitybrowse	PUBLISHED	GOVERNMENT_API	2026-04-06 09:34:55.763	2026-04-06 12:02:02.945	6	5	Bishan
616	Sales Ended	68 Geylang Bahru\nVenue: ORA Collective 心語軒SingaporeMultiple dates\nPrice: From $93.31	CULTURE	ORA Collective 心語軒SingaporeMultiple dates	1.3521	103.8198	2026-04-04 07:13:18.794	2027-04-04 07:13:18.794	https://www.eventbrite.sg/e/comprehensive-zi-wei-analysis-annual-luck-forecast-tickets-1985557971342?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:18.795	2026-04-05 12:29:37.298	6	5	Bishan
574	Stories of Summer	A wind quintet concert featuring SNAFU Wind Quintet, exploring the shifting moods of summer.	CULTURE	3 Conservatory Drive, Singapore, 117376, Singapore	1.30217247368966	103.772946870156	2026-04-09 11:00:00	2026-04-09 12:30:00	https://www.eventbrite.sg/e/stories-of-summer-tickets-1983888007435	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.522	2026-04-06 09:34:55.728	6	5	Clementi
112	Floral Henna Art	This workshop introduces the bold and flowing style of Arabic henna, explaining how florals represent beauty, celebration and feminity across the region. It highlights the significance of movement, contrast and simplicity in Arabic design traditions.  Accessibility options: Wheelchair accessible\nGenres: heritage, visualArts, family-friendly, senior-friendly, accessibility-friendly\nCategory: General\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $58	CULTURE	970 GEYLANG ROAD, Singapore 423492	1.31574854825643	103.897424591098	2026-05-09 00:00:00	2026-05-09 00:00:00	https://www.sgculturepass.gov.sg/events/655278?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.421	2026-04-06 08:54:46.759	6	4	Paya Lebar
113	Mandala Henna Art	This workshop introduces participants the traditional and symbolic elements of Indian mandala henna art, helping them build confidence in circular patterns and harmonious symmetry.  Accessibility options: Wheelchair accessible\nGenres: heritage, visualArts, family-friendly, senior-friendly, accessibility-friendly\nCategory: General\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $58	CULTURE	970 GEYLANG ROAD, Singapore 423492	1.31574854825643	103.897424591098	2026-05-09 00:00:00	2026-05-09 00:00:00	https://www.sgculturepass.gov.sg/events/655496?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.423	2026-04-06 08:54:46.761	6	4	Paya Lebar
120	Chinese Children Drama – The Three Little Pigs and Little Red Riding Hood, 华语儿童剧《三只小猪与小红帽》	In the beautiful forest, there lived three little pigs and their good friend Little Red Riding Hood. The three little pigs' mother thought that since they had grown up, they should learn to build their own houses. So, the eldest pig built a house of straw, the second pig built a house with tree branches, and only the youngest pig, the most diligent, built a house of stone.Little Red Riding Hood’s grandmother fell ill, and Little Red Riding Hood decided to walk through the forest to visit her. Hiding in the shadows, a family of wolves was secretly watching everything. They set a trap to try and eat the three little pigs and Little Red Riding Hood. Will the wolves' cunning plan succeed?  Accessibility options: Wheelchair accessible\nGenres: theatre, family-friendly, accessibility-friendly, couple-friendly\nCategory: TBA\nLanguage: Mandarin\nAccessibility: Wheelchair accessible\nPrice: From $35	CULTURE	SCHOOL OF THE ARTS (SOTA), 1 ZUBIR SAID DRIVE, Singapore 227968	1.29936480411316	103.848687419363	2026-05-09 00:00:00	2026-05-10 00:00:00	https://www.sgculturepass.gov.sg/events/riding0526?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.435	2026-04-06 08:54:46.769	6	4	Museum
212	Singapore River Cruise by WaterB	WaterB River Cruise offers a unique and immersive voyage along the iconic Singapore River, bringing Singapore’s rich history to life. As you sail along the same routes once traversed by traditional bumboats, you’ll experience the sights and stories that have shaped the city’s vibrant past. Blending heritage with innovation, WaterB is committed to sustainable tourism, operating a fleet of eco-friendly electric boats that preserve the river’s charm while reducing environmental impact. We operate daily from 2pm to 9pm with departures approximately every 30 minutes. The duration is approximately 40 minutes and equipped with video commentary focusing on the rich cultural and historical significance of the Singapore River.\nGenres: heritage, family-friendly\nCategory: General\nLanguage: English\nPrice: From $25	CULTURE	MARINA BAY SANDS (ARTSCIENCE MUSEUM), 6 BAYFRONT AVENUE, Singapore 018974	1.28622395876272	103.859271121589	2025-09-01 00:00:00	2026-06-25 00:00:00	https://www.sgculturepass.gov.sg/events/351142?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.574	2026-04-06 08:54:46.893	6	4	Downtown Core
903	Reits Symposium 2026	Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).	CULTURE	Singapore	1.3521	103.8198	2026-04-06 09:34:55.764	2027-04-06 09:34:55.764	https://www.eventbrite.sg/e/reits-symposium-2026-tickets-1985041870671?aff=ebdssbcitybrowse	PUBLISHED	GOVERNMENT_API	2026-04-06 09:34:55.765	2026-04-06 12:02:02.948	6	5	Bishan
904	Strengthening Parent Youth Relationships Managing Emotions	Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).	CULTURE	Singapore	1.3521	103.8198	2026-04-06 09:34:55.766	2027-04-06 09:34:55.766	https://www.eventbrite.sg/e/strengthening-parent-youth-relationships-managing-emotions-tickets-1984112810828?aff=ebdssbcitybrowse	PUBLISHED	GOVERNMENT_API	2026-04-06 09:34:55.766	2026-04-06 12:02:02.949	6	5	Bishan
906	Researching Your 20th Century Ancestors	Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).	CULTURE	Singapore	1.3521	103.8198	2026-04-06 09:34:55.768	2027-04-06 09:34:55.768	https://www.eventbrite.co.uk/e/researching-your-20th-century-ancestors-tickets-1982962227402?aff=ebdssbcitybrowse	PUBLISHED	GOVERNMENT_API	2026-04-06 09:34:55.769	2026-04-06 12:02:02.952	6	5	Bishan
907	Attorneys Deputies And Decision Making	Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).	CULTURE	Singapore	1.3521	103.8198	2026-04-06 09:34:55.77	2027-04-06 09:34:55.77	https://www.eventbrite.co.uk/e/attorneys-deputies-and-decision-making-tickets-1978156011882?aff=ebdssbcitybrowse	PUBLISHED	GOVERNMENT_API	2026-04-06 09:34:55.77	2026-04-06 12:02:02.954	6	5	Bishan
908	Brain Behavior Mind 2026 Spring Conference	Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).	CULTURE	Singapore	1.3521	103.8198	2026-04-06 09:34:55.771	2027-04-06 09:34:55.771	https://www.eventbrite.com/e/brain-behavior-mind-2026-spring-conference-tickets-1976738810996?aff=ebdssbcitybrowse	PUBLISHED	GOVERNMENT_API	2026-04-06 09:34:55.771	2026-04-06 12:02:02.955	6	5	Bishan
909	Prevent In Education Early Years Foundation Stage Training	Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).	CULTURE	Singapore	1.3521	103.8198	2026-04-06 09:34:55.772	2027-04-06 09:34:55.772	https://www.eventbrite.co.uk/e/prevent-in-education-early-years-foundation-stage-training-tickets-1535605771199?aff=ebdssbcitybrowse	PUBLISHED	GOVERNMENT_API	2026-04-06 09:34:55.773	2026-04-06 12:02:02.956	6	5	Bishan
910	How To Do A Venture Capital Financing	Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).	CULTURE	Singapore	1.3521	103.8198	2026-04-06 09:34:55.773	2027-04-06 09:34:55.773	https://www.eventbrite.ca/e/how-to-do-a-venture-capital-financing-tickets-812165377507?aff=ebdssbcitybrowse	PUBLISHED	GOVERNMENT_API	2026-04-06 09:34:55.774	2026-04-06 12:02:02.958	6	5	Bishan
911	One Family Unbroken The Musical	Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).	CULTURE	Singapore	1.3521	103.8198	2026-04-06 09:34:55.774	2027-04-06 09:34:55.774	https://www.eventbrite.sg/e/one-family-unbroken-the-musical-tickets-1981980190102?aff=ebdssbcitybrowse	PUBLISHED	GOVERNMENT_API	2026-04-06 09:34:55.775	2026-04-06 12:02:02.959	6	5	Bishan
201	Acrylic Painting Workshop	Unwind, explore, and create at our Art Jam sessions — a cosy, free-and-easy painting experience for all ages. Whether you’re a complete beginner or an experienced artist, our friendly instructors are on hand to guide you with tips, techniques, and colour ideas. Choose your canvas size, pick from our range of quality paints and brushes, and enjoy a relaxing time expressing your creativity in our beautifully designed studio. Perfect for friends, families, dates, or a little self-care time, every Art Jam ends with a personalised artwork you’ll be proud to take home.  The first 10 Coffee Meets Bagel couples get priority access for the 15 February workshop with SG Culture Pass credits, and a limited-edition flower bouquet for each couple. Find out more in the Coffee Meets Bagel app and their social media platforms.\nGenres: visualArts, couple-friendly\nCategory: General\nLanguage: English\nPrice: From $50	CULTURE	SIN MING PLAZA, 6 SIN MING ROAD, Singapore 575585	1.3528637342999	103.836407211393	2025-12-13 00:00:00	2026-06-17 00:00:00	https://www.sgculturepass.gov.sg/events/625707?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.558	2026-04-06 08:54:46.881	6	4	Bishan
265	Mt. Fuji (Textured) Knife Painting Workshop	In this hands-on session, participants will learn to paint Mt. Fuji using palette knives and acrylics, with a focus on building texture and form through layering techniques. The workshop introduces key skills such as shaping with strokes, blending colours, and creating contrast to define landscapes. Designed for beginners and casual learners, it offers guided practice in a relaxed setting that encourages experimentation and enjoyment of the painting process.  This is a beginner-friendly guided session; no prior art experience is required! All workshop art materials will be provided.  Complimentary drinks available: packet drinks, bottled water, and instant tea or coffee.  About the Instructor Jae Tay is the founder of Artify Studio and a passionate educator with over 15 years of teaching experience. Since 2014, she has guided countless beginners through accessible and enjoyable art sessions focusing on soft guidance, creative exploration, and building confidence. Her warm, down-to-eart	CULTURE	HOPE CHURCH SINGAPORE, 200 JALAN SULTAN, Singapore 199018	1.30397881313463	103.861554245252	2025-10-24 00:00:00	2026-07-30 00:00:00	https://www.sgculturepass.gov.sg/events/lite_mtfujitexturedknife1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.651	2026-04-06 08:54:46.957	6	4	Rochor
119	Royal Arch Henna Art	This workshop highlights the influence of Mughal architecture seen in Pakistani henna, focusing on arches, pillars and domes found in historic palaces. Participants learn how henna reflects architecture, royalty and craftmanship passed down through generations.  Accessibility options: Wheelchair accessible\nGenres: heritage, visualArts, family-friendly, accessibility-friendly\nCategory: General\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $58	CULTURE	970 GEYLANG ROAD, Singapore 423492	1.31574854825643	103.897424591098	2026-05-10 00:00:00	2026-05-10 00:00:00	https://www.sgculturepass.gov.sg/events/655267?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.434	2026-04-06 08:54:46.768	6	4	Paya Lebar
204	Flowers & Birds Painting: An Introduction to Chinese Brush Art	Discover the elegance of Chinese brush art in Flowers & Birds Painting: An Introduction to Chinese Brush Art. This 1.5-hour workshop explores the rich heritage of Chinese painting, focusing on the symbolic flowers and birds motif that reflects harmony between art, nature, and philosophy.  Participants will uncover the cultural significance of such works within Singapore’s Chinese community — from homes and temples to scrolls passed down through generations. With hands-on guidance, they will learn brush techniques and create their own expressive piece.  Brought to you by Trendsen Cultural Enterprise. Use your **$100 SG Culture Pass credits** for this workshop.  Note: The workshop will be conducted either at Arts Resource Hub @ 42 Waterloo Street or a classroom at Waterloo Centre. Both locations are located within 3 mins walk from Bras Basah MRT Station Exit E and 5 mins walk from Bencoolen MRT Station Exit B. Participants will receive an email with the exact location at least three days	CULTURE	42 WATERLOO STREET, Singapore 187951	1.29839675246549	103.850923236615	2026-01-10 00:00:00	2026-06-20 00:00:00	https://www.sgculturepass.gov.sg/events/600916?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.563	2026-04-06 08:54:46.884	6	4	Museum
193	Broderie Anglaise Workshop - Eyelets & Stems	Have you ever wondered how those delicate cut-outs in summer dresses or kebayas are made, or wished you could turn a tiny hole in your blouse into something beautiful instead of hiding it? Broderie Anglaise lets you do exactly that—transforming fabric with graceful, lacy openings and stitched details. In these Broderie Anglaise workshops, textile artist Agatha “Agy” Lee shares how this heritage technique continues to live on in her art practice. Drawing from her own artwork, she introduces Broderie Anglaise as both a functional and expressive stitch language.  This Eyelets and Stems workshop is suitable for sewists who want to learn the basics of broderie anglaise. Guided by textile artist, Agy, you will learn how to make stem stitches, basic eyelets with satin stitch, and buttonhole stitches. These are the foundation stitches for creating beautiful patterns on fabric. Participants will learn how carefully placed holes, stitched edges and negative space can introduce lightness and text	CULTURE	LITTLE INDIA CONSERVATION AREA, 29 PERAK ROAD, Singapore 208146	1.30463121379269	103.853449303785	2026-05-23 00:00:00	2026-06-06 00:00:00	https://www.sgculturepass.gov.sg/events/321412?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.547	2026-04-06 08:54:46.871	6	4	Rochor
912	Love Amidst The Flames Of War	Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).	CULTURE	Singapore	1.3521	103.8198	2026-04-06 09:34:55.776	2027-04-06 09:34:55.776	https://www.eventbrite.sg/e/love-amidst-the-flames-of-war-tickets-1983509988771?aff=ebdssbcitybrowse	PUBLISHED	GOVERNMENT_API	2026-04-06 09:34:55.776	2026-04-06 12:02:02.96	6	5	Bishan
913	In Ac Chord Sonatas For Cello Piano	Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).	CULTURE	Singapore	1.3521	103.8198	2026-04-06 09:34:55.777	2027-04-06 09:34:55.777	https://www.eventbrite.sg/e/in-ac-chord-sonatas-for-cello-piano-tickets-1978958486104?aff=ebdssbcitybrowse	PUBLISHED	GOVERNMENT_API	2026-04-06 09:34:55.777	2026-04-06 12:02:02.962	6	5	Bishan
914	Ginnyjayna The Tempting Venom 1st Fan Meeting In Singapore	Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).	CULTURE	Singapore	1.3521	103.8198	2026-04-06 09:34:55.778	2027-04-06 09:34:55.778	https://www.eventbrite.sg/e/ginnyjayna-the-tempting-venom-1st-fan-meeting-in-singapore-tickets-1982106702504?aff=ebdssbcitybrowse	PUBLISHED	GOVERNMENT_API	2026-04-06 09:34:55.779	2026-04-06 12:02:02.963	6	5	Bishan
915	Oculus Dei An Afternoon	Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).	CULTURE	Singapore	1.3521	103.8198	2026-04-06 09:34:55.78	2027-04-06 09:34:55.78	https://www.eventbrite.sg/e/oculus-dei-an-afternoon-tickets-1979452466613?aff=ebdssbcitybrowse	PUBLISHED	GOVERNMENT_API	2026-04-06 09:34:55.78	2026-04-06 12:02:02.964	6	5	Bishan
916	Singapore International Festival of Arts 2026: LACRIMA	A secret couture wedding dress commission unveils hidden labour by global artisans, revealing the human cost behind high fashion.	CULTURE	Singtel Waterfront Theatre at Esplanade	1.2898	103.8553	2026-05-15 19:30:00	2026-05-15 22:30:00	https://www.esplanade.com/whats-on/2026/singapore-international-festival-of-arts-2026-lacrima	PUBLISHED	GOVERNMENT_API	2026-04-06 09:35:03.699	2026-04-06 12:02:15.604	6	8	Singapore River
50	Chinese Brush Painting workshop	Learn the art of Chinese brush painting in a bi-lingual teaching (Mandarin and English) environment. The workshop covers the traditional process of using Chinese ink, rice papers, chinese brushes and related tools to create a beautiful Chinese painting. By experienced and professional artist Mr Paul Lee.\nGenres: heritage, visualArts\nCategory: TBA\nLanguage: English\nPrice: From $46	CULTURE	GRAND MERCURE ROXY HOTEL, 50 EAST COAST ROAD, Singapore 428769	1.30335696401522	103.904685504029	2026-01-18 00:00:00	2026-04-20 00:00:00	https://www.sgculturepass.gov.sg/events/lite_chinesepainting00009?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.33	2026-04-06 08:54:46.684	6	4	Marine Parade
122	Pencil Drawing Workshop	Learn the basic pencil techniques to sketch and draw with confidence. The workshop will teach pencil tones, light and shadow,and basic perspectives. By professional and experienced artist Mr Paul Lee.\nGenres: visualArts\nCategory: TBA\nLanguage: English\nPrice: From $46	CULTURE	GRAND MERCURE ROXY HOTEL, 50 EAST COAST ROAD, Singapore 428769	1.30335696401522	103.904685504029	2026-01-04 00:00:00	2026-05-10 00:00:00	https://www.sgculturepass.gov.sg/events/lite_pencildrawing0006?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.438	2026-04-06 08:54:46.771	6	4	Marine Parade
126	Floral Lampworking Workshop by Gurasu House	Craft your very own glass flower in our cosy, flame-lit studio! This truly hands-on session is perfect for beginners — no experience needed.  You’ll learn the basics of lampworking, including melting glass rods, shaping petals with tools, and assembling your flower into a stunning keepsake.\nGenres: visualArts\nCategory: General\nLanguage: English\nPrice: From $158	CULTURE	KAPO FACTORY BUILDING, 80 PLAYFAIR ROAD, Singapore 367998	1.33700785867103	103.88643482024	2026-02-01 00:00:00	2026-05-15 00:00:00	https://www.sgculturepass.gov.sg/events/p9260550u?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.445	2026-04-06 08:54:46.775	6	4	Geylang
128	Fantasia: Yan Huichang and SCO	A Galore of MasterpiecesConductor Yan Huichang's rendition of Terracotta Warriors Fantasia, written by renowned composer Peng Xiuwen, is an undisputed masterpiece in the Chinese music circle. This season, Master Yan will return to the stage with SCO and present his best works. Additionally, he will collaborate with SCO Concertmaster Li Baoshun to perform Jianmin Wang's Erhu Rhapsody No. 2.\nGenres: music, senior-friendly\nCategory: General\nLanguage: Mandarin, English\nPrice: From $20	CULTURE	FORMER SINGAPORE CONFERENCE HALL AND TRADE UNION HOUSE, 7 SHENTON WAY, Singapore 068810	1.27601990655194	103.848835345266	2026-05-16 00:00:00	2026-05-16 00:00:00	https://www.sgculturepass.gov.sg/events/fantasia0526?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.449	2026-04-06 08:54:46.777	6	4	Downtown Core
535	REITs Symposium 2026	Singapore’s Premier REIT Conference for Investors, Industry Leaders and Market Innovators to Share Financial Insights.	CULTURE	Suntec Convention Centre, Level 3, Summit 1 and 2., Singapore, 039593, Singapore	1.29350132535558	103.857307495824	2026-05-23 02:00:00	2026-05-23 09:00:00	https://www.eventbrite.sg/e/reits-symposium-2026-tickets-1985041870671	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.421	2026-04-06 09:34:55.73	6	5	Rochor
895	Fm Bedroom Cuts 90s00s Hip Hop Rb On Turntables	Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).	CULTURE	Singapore	1.3521	103.8198	2026-04-06 09:34:55.754	2027-04-06 09:34:55.754	https://www.eventbrite.sg/e/fm-bedroom-cuts-90s00s-hip-hop-rb-on-turntables-tickets-1984288313762?aff=ebdssbcitybrowsenightlife	PUBLISHED	GOVERNMENT_API	2026-04-06 09:34:55.754	2026-04-06 12:02:02.927	6	5	Bishan
902	Singapore Yachting Festival 2026	Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).	CULTURE	Singapore	1.3521	103.8198	2026-04-06 09:34:55.763	2027-04-06 09:34:55.763	https://www.eventbrite.sg/e/singapore-yachting-festival-2026-tickets-1980046031983?aff=ebdssbcitybrowse	PUBLISHED	GOVERNMENT_API	2026-04-06 09:34:55.764	2026-04-06 12:02:02.946	6	5	Bishan
905	Seminar On Big Data Data Science And Machine Learning	Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).	CULTURE	Singapore	1.3521	103.8198	2026-04-06 09:34:55.767	2027-04-06 09:34:55.767	https://www.eventbrite.com/e/seminar-on-big-data-data-science-and-machine-learning-tickets-787580734177?aff=ebdssbcitybrowse	PUBLISHED	GOVERNMENT_API	2026-04-06 09:34:55.767	2026-04-06 12:02:02.951	6	5	Bishan
917	Buddhist Wisdom For Human Happiness With Prof Guang Xing	Imported from Eventbrite Singapore (limited metadata due to scraping restrictions).	CULTURE	Singapore	1.3521	103.8198	2026-04-06 12:02:02.966	2027-04-06 12:02:02.966	https://www.eventbrite.sg/e/buddhist-wisdom-for-human-happiness-with-prof-guang-xing-tickets-1973011660990?aff=ebdssbcitybrowse	PUBLISHED	GOVERNMENT_API	2026-04-06 12:02:02.967	2026-04-06 12:02:02.967	6	5	Bishan
266	Virtù d'Arte	This piano recital aims to showcase a wide range of classical piano music from the Romantic to early Modern period. With works from composers such as Beethoven, Medtner and Berg, this performance explores the evolution of musical language, from structural clarity to heightened chromaticism and atonality.  The program will consist of:  Beethoven Piano Sonata Appassionata No. 23 Op. 57 Medtner Sonata Tragica Op. 39 No. 5 Berg Piano Sonata Chopin Ballade No. 4 Op. 52 Ravel Alborada del gracioso Rachmaninoff Étude-Tableaux Op. 39 No. 5 & 6  The concert takes place at Esplanade Recital Studio, 6 August 2026, at 7.30pm\nGenres: music\nCategory: TBA\nLanguage: English\nPrice: From $20	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-08-06 00:00:00	2026-08-06 00:00:00	https://www.sgculturepass.gov.sg/events/arte0826?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.653	2026-04-06 08:54:46.958	6	4	Singapore River
135	Triad Trails	Triad Trails™ is Singapore's 1st Ever Tour led by Ex-Gang Members. Explore hidden stories in the city's mysterious alleys, unveiling Singapore's intriguing past!\nGenres: heritage\nCategory: General\nLanguage: English, Mandarin\nPrice: From $60	CULTURE	SINGAPORE 'YU HUANG GONG' TEMPLE OF HEAVENLY JADE EMPEROR, 158 TELOK AYER STREET, Singapore 068613	1.28132068979996	103.847451460985	2025-09-01 00:00:00	2026-05-16 00:00:00	https://www.sgculturepass.gov.sg/events/AOLTRIAD?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.461	2026-04-06 08:54:46.785	6	4	Downtown Core
254	Broadway Beng 20th Anniversary TWENTY POON PIPI	Broadway Beng 20th Anniversary TWENTY POON PIPI  Blow your whistle - as the wonderful worlds of the Broadway Top Hat and the Ah Beng Gold Chain come together for the 20th anniversary celebration of our beloved Broadway Beng!   This July, elevated by a mini-combo orchestra, this East meets West, Hokkien spewing, Broadway crooning, YAN TAO (gorgeous) local superstar takes to (drumroll pls ....) the Esplanade Concert Hall! With his hallmark tongue in cheek humour and his feet tapping, heart stopping, honey-dripping vocals, YOU die die cannot miss this Full Tux, Full Luxe affair!   You must catch tok kong mini orchestra, sibeh chio Chio Buuuuuus plus the one and only Sebastian Tan as your Broadway Beng!  That's one helluva great time as we celebrate by whistling with pure joy -  TWENTY POON PIPI!  Broadway Beng's 20th Anniversary At the Esplanade Concert Hall 10 and 11 July 2026 730 pm  Two shows only! So avoid disappointment by getting your tickets NOW  PS. ... don't forget your Ah Kong (	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-07-10 00:00:00	2026-07-11 00:00:00	https://www.sgculturepass.gov.sg/events/BENG2026?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.636	2026-04-06 08:54:46.945	6	4	Singapore River
286	Peranakan Tiles Relief Painting Workshop with a Clay & Puffy Paint Twist	PERANAKAN TILES RELIEF ART WORKSHOP WITH A TWIST Bringing Heritage to Life with Clay & Puffy Paint   WORKSHOP OVERVIEW  This hands-on session reimagines iconic Peranakan tiles through a tactile twist – participants will create their own relief-style art pieces on either canvas or ceramic tiles, using air-dry clay and puffy paint to replicate the intricate, raised patterns of traditional Peranakan craftsmanship. The workshop explores the cultural significance of Peranakan tile motifs while teaching practical techniques for building texture and layering vibrant, heritage-inspired colors.  WORKSHOP DETAILS  Duration: 3 hours (10:00 AM – 1:00 PM / 2:00 PM – 5:00 PM; select slot upon booking) Venue: THEARTHAUS - #02-09 Katong Square* Class Size: Max 5 participants per session (to ensure personalized guidance) Target Audience: All ages 10 and above (family and intergenerational sessions encouraged)* Heritage enthusiasts, craft lovers, and anyone interested in Singapore’s cultural art forms  	CULTURE	HOTEL INDIGO SINGAPORE KATONG, 86 EAST COAST ROAD, Singapore 428788	1.3051475444886	103.904358869276	2026-03-04 00:00:00	2026-09-26 00:00:00	https://www.sgculturepass.gov.sg/events/lite_thearthaus1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.684	2026-04-06 08:54:46.978	6	4	Marine Parade
537	Escuela para Directivos	Un ciclo de 10 encuentros para desarrollar competencias clave en liderazgo, gestión y mejora continúa en el ámbito educativo	CULTURE	Online	1.3521	103.8198	2026-04-14 21:30:00	2027-04-04 03:07:25.427	https://www.eventbrite.com.ar/e/escuela-para-directivos-tickets-1979557060456	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.427	2026-04-06 09:34:55.732	6	5	Bishan
288	Punggol Waterway Park Nature and Heritage Kayak Tour	The Punggol Waterway Heritage and Nature Tour offers an immersive experience that brings together contemporary urban design, lush natural landscapes, and the rich heritage of this historic district. Once a kampong and later a bustling pig-farming hub, Punggol has transformed into a modern eco-town while preserving traces of its past.\nGenres: heritage, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $59.9	CULTURE	NURTURESTARS CHILD CARE, 9 SENTUL CRESCENT, Singapore 828654	1.41011328605699	103.906031930618	2026-01-24 00:00:00	2026-10-04 00:00:00	https://www.sgculturepass.gov.sg/events/605082?lang=en	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.687	2026-04-06 07:36:42.003	6	4	Punggol
843	Japanese Tea Masterclass - From Leaf to Cup	Understand Japanese tea categories and processing with a guided tasting of ceremonial grade matcha and premium Japanese teas.	CULTURE	86 East Coast Road, ##01-08, Singapore, 428788, Singapore	1.3051475444886	103.904358869276	2026-04-18 02:00:00	2026-04-18 05:00:00	https://www.eventbrite.sg/e/japanese-tea-masterclass-from-leaf-to-cup-tickets-1986184455172	CANCELLED	GOVERNMENT_API	2026-04-05 03:12:05.478	2026-04-06 09:34:55.741	6	5	Marine Parade
869	Guitar Courses @ SAFRA Punggol	Choose your trial lessons for guitar or ukulele courses. Learn with expert teachers using Yamaha Music Foundation materials!	CULTURE	9 Sentul Crescent, #03-02/03, Singapore, Singapore 828654, Singapore	1.41011328605699	103.906031930618	2026-04-09 12:00:00	2026-04-09 12:30:00	https://www.eventbrite.sg/e/guitar-courses-safra-punggol-tickets-1985708920836	CANCELLED	GOVERNMENT_API	2026-04-05 07:52:01.692	2026-04-05 12:29:37.308	6	5	Punggol
870	Guitar Courses @ SAFRA Punggol	Choose your trial lessons for guitar or ukulele courses. Learn with expert teachers using Yamaha Music Foundation materials!	CULTURE	9 Sentul Crescent, #03-02/03, Singapore, Singapore 828654, Singapore	1.41011328605699	103.906031930618	2024-10-24 07:00:00	2026-04-12 07:00:00	https://www.eventbrite.sg/e/guitar-courses-safra-punggol-tickets-979963496197?aff=ebdssbcitybrowsenightlife	CANCELLED	GOVERNMENT_API	2026-04-05 07:52:01.823	2026-04-05 12:29:37.308	6	5	Punggol
844	Pandan x Milo Fusion Cake Workshop | Beginner-Friendly Baking Class	Hands-on beginner baking workshop creating a Pandan x Milo fusion cake with chiffon, brownie, and whipped cream.	CULTURE	Smith Street, Singapore, Singapore	1.28318807807282	103.843020853379	2026-04-18 03:00:00	2026-04-18 05:00:00	https://www.eventbrite.sg/e/pandan-x-milo-fusion-cake-workshop-beginner-friendly-baking-class-tickets-1985980010673	CANCELLED	GOVERNMENT_API	2026-04-05 03:12:05.481	2026-04-06 09:34:55.743	6	5	Outram
139	Coloured Pencils Workshop	Learn the basic techniques of using coloured pencils to create fine art works with confidence and at ease. Explore the skills required for blending and toning for different desired effects. By experienced and professional artist Mr Paul Lee.\nGenres: visualArts\nCategory: TBA\nLanguage: English\nPrice: From $46	CULTURE	GRAND MERCURE ROXY HOTEL, 50 EAST COAST ROAD, Singapore 428769	1.30335696401522	103.904685504029	2026-01-25 00:00:00	2026-05-17 00:00:00	https://www.sgculturepass.gov.sg/events/lite_colouredpencils00012?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.467	2026-04-06 08:54:46.791	6	4	Marine Parade
207	Play and Sing Like a Pro	Discover how to play and sing like a pro in a fun, interactive, and hands-on workshop using a Smart Guitar—no prior music experience needed! If you've ever been interested in playing and singing but weren't sure how to start, this beginner-friendly workshop is the perfect opportunity to turn that interest into reality. Whether you're a complete beginner or just looking to explore something new, you'll be guided through the process of unlocking your inner musician. With limited seats available, don't miss your chance to learn how to play and sing like a pro!  Please note: This workshop is held at The Singing Loft @ New Bahru (46 Kim Yam Road #04-04, Lift Lobby A, Singapore 239351). The only exception is on 3 March 2026, when the workshop will take place at Living Hub by Lions Befrienders (170 Stirling Road #01-1121, Singapore 140170), specifically welcoming seniors aged 50 and above from the Queenstown area.\nPrice: 98\nLanguage: English\nKeywords: music	CULTURE	Singapore	1.3521	103.8198	2026-01-31 16:00:00	2026-06-21 15:59:59	https://www.sgculturepass.gov.sg/events/188985	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.567	2026-04-05 12:29:37.335	6	4	Bishan
877	Mini-Bouquet Lampworking Workshop (Beginner)	Step into a cosy, flame-lit studio in Singapore and discover the mesmerizing art of lampworking. This beginner-friendly workshop invites you to melt, cut, and shape glass using specialized tools under expert guidance. Whether you are looking for a unique creative outlet or a personalized gift, this hands-on session offers a warm and welcoming introduction to glass artistry.  During this 2-hour experience, you will craft a beautiful mini glass bouquet featuring up to three flowers and two leaves in your choice of vibrant colors. The session includes a charming blindbox ceramic vase to display your floral creation perfectly. With all safety gear and materials provided, you can focus entirely on the magical process of watching raw glass bloom into art.\nGenres: heritage, visualArts, couple-friendly\nCategory: General\nLanguage: English\nPrice: From $158	CULTURE	KAPO FACTORY BUILDING, 80 PLAYFAIR ROAD, Singapore 367998	1.33700785867103	103.88643482024	2026-04-06 00:00:00	2026-09-30 00:00:00	https://www.sgculturepass.gov.sg/events/p6shxbx88?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-06 06:51:26.075	2026-04-06 08:54:46.98	6	4	Geylang
879	Oculus Dei: An Afternoon	That afternoon... a film screening... avant-garde... experimental... come... come now.	CULTURE	2 Orchard Link, #04-05, Singapore, 237978, Singapore	1.30101095339562	103.835724109292	2026-04-11 06:00:00	2026-04-11 08:30:00	https://www.eventbrite.sg/e/oculus-dei-an-afternoon-tickets-1979452466613	CANCELLED	GOVERNMENT_API	2026-04-06 06:54:10.94	2026-04-06 09:34:55.747	6	5	Orchard
883	THE TRAGEDY OF QIN XIANGLIAN 《秦香莲》	Betrayed but unbroken. One woman's quest for justice will move your heart. A timeless tale of courage, truth, and redemption on stage.	CULTURE	1 Straits Boulevard, Singapore, 018906, Singapore	1.27582919242099	103.849576388626	2026-04-11 11:45:00	2026-04-11 14:00:00	https://www.eventbrite.sg/e/the-tragedy-of-qin-xianglian-tickets-1984284995838	CANCELLED	GOVERNMENT_API	2026-04-06 06:54:11.006	2026-04-06 09:34:55.751	6	5	Downtown Core
66	Henna & Beyond	In this 2-hour workshop, participants will journey through the traditional roots and contemporary expressions of henna. Going beyond body adornment, this session offers a hands-on exploration of henna-inspired art applied to non-traditional surfaces like pebbles and ceramic tiles. Blending storytelling, design techniques, and mindful creation, participants will discover how henna can be a medium for both connection and self-expression  Accessibility Options: Wheelchair accessible\nGenres: heritage, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $38	CULTURE	970 GEYLANG ROAD, Singapore 423492	1.31574854825643	103.897424591098	2025-09-11 00:00:00	2026-04-25 00:00:00	https://www.sgculturepass.gov.sg/events/564417?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.352	2026-04-06 08:54:46.708	6	4	Paya Lebar
884	OCBC-Great Eastern Pickleball Series at The Kallang	Sign up now for the OCBC-Great Eastern Pickleball Series at The Kallang! This Learn-to-Play session will introduce you to the fundamentals, covering everything from basic rules and scoring to key techniques and gameplay strategies.	OTHER	Hard Courts	1.3028	103.8752	2026-04-06 06:54:13.537	2027-04-06 06:54:13.537	https://www.thekallang.com.sg/events/ocbc-great-eastern-pickleball-series-the-kallang	PUBLISHED	GOVERNMENT_API	2026-04-06 06:54:13.537	2026-04-06 12:02:06.222	6	7	Kallang
149	[AFCC 2026 Public Programme] WonderWorlds: Stories You Can Build	Join Lena Lok and the team from Art Wonderland in a fun, family-friendly workshop where stories come alive through art! Parents and children will turn picture books into imaginative worlds using drawing, model-making, and creative play— discovering how storytelling and art can spark imagination, collaboration, and meaningful learning together.  Accessibility options: Wheelchair accessible\nGenres: literaryArts, family-friendly, accessibility-friendly\nCategory: General\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $25	CULTURE	CENTRAL PUBLIC LIBRARY, 100 VICTORIA STREET, Singapore 188064	1.29743229408405	103.854071363949	2026-05-23 00:00:00	2026-05-23 00:00:00	https://www.sgculturepass.gov.sg/events/AF26PPW1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.482	2026-04-06 08:54:46.806	6	4	Museum
654	Eric Chou《Odyssey · Stars》 - Singapore	Mandopop sensation Eric Chou (周興哲) is set to make a stellar return to Singapore with his brand-new world tour, 《Odyssey · Stars旅程 · 星空》, taking place on 11 & 12 April 2026 at the Singapore Indoor Stadium.	CULTURE	Singapore Indoor Stadium	1.3028	103.8752	2026-04-11 00:00:00	2026-04-12 15:00:00	https://www.thekallang.com.sg/events/eric-chouodyssey-stars-singapore	PUBLISHED	GOVERNMENT_API	2026-04-04 07:13:21.4	2026-04-06 12:02:06.214	6	7	Kallang
885	AVENGED SEVENFOLD ASIA TOUR 2026	For the first time in 11 years, Avenged Sevenfold is coming back — and they’re bringing a night of powerhouse performances spanning their entire iconic career.	CULTURE	Singapore Indoor Stadium	1.3028	103.8752	2026-10-13 00:00:00	2027-04-06 06:54:13.591	https://www.thekallang.com.sg/events/avenged-sevenfold-asia-tour-2026	PUBLISHED	GOVERNMENT_API	2026-04-06 06:54:13.591	2026-04-06 12:02:06.241	6	7	Kallang
886	PGL Major Singapore 2026	The PGL Major Singapore 2026 is a Counter-Strike 2 Major featuring 32 teams, held Nov 25 – Dec 13, 2026 in Singapore with a US$1.25M prize pool. The finals (Dec 10–13) take place at the Singapore Indoor Stadium. It is the first CS2 Major in Southeast Asia.	OTHER	Singapore Indoor Stadium	1.3028	103.8752	2026-04-06 06:54:13.609	2027-04-06 06:54:13.609	https://www.thekallang.com.sg/events/pgl-major-singapore-2026	PUBLISHED	GOVERNMENT_API	2026-04-06 06:54:13.609	2026-04-06 12:02:06.246	6	7	Kallang
878	Seminar on Big Data, Data Science and Machine Learning	This seminar will introduce key concepts, methodologies, and best practices with respect to Big Data, Data Science and Machine Learning.	CULTURE	Online	1.3521	103.8198	2026-04-14 15:00:00	2026-04-14 16:30:00	https://www.eventbrite.com/e/seminar-on-big-data-data-science-and-machine-learning-tickets-787580734177	CANCELLED	GOVERNMENT_API	2026-04-06 06:54:10.912	2026-04-06 09:34:55.747	6	5	Bishan
880	Buddhist Wisdom for Human Happiness with Prof. Guang Xing	Explore Buddhist wisdom with Prof. Guang Xing on finding real happiness and overcoming suffering through mindful living.	CULTURE	438 Dunearn Road, Singapore, 289613, Singapore	1.32532058630859	103.809744308121	2026-04-12 02:00:00	2026-04-12 05:00:00	https://www.eventbrite.sg/e/buddhist-wisdom-for-human-happiness-with-prof-guang-xing-tickets-1973011660990	CANCELLED	GOVERNMENT_API	2026-04-06 06:54:10.944	2026-04-06 09:34:55.748	6	5	Bukit Timah
881	David Chiang’s Violin Graduation Recital	Come celebrate David Chiang’s epic violin graduation recital live—pure talent you don’t wanna miss!	CULTURE	1 Old Parliament Lane, Singapore, 179429, Singapore	1.28868822638874	103.851117733194	2026-06-26 11:30:00	2026-06-26 12:30:00	https://www.eventbrite.sg/e/david-chiangs-violin-graduation-recital-tickets-1980462583901	CANCELLED	GOVERNMENT_API	2026-04-06 06:54:10.958	2026-04-06 09:34:55.749	6	5	Singapore River
882	Embracing Asian Family Businesses 家春秋	Celebrating Yesterday. Synergizing Today. Transforming Tomorrow.	CULTURE	600 North Bridge Road, #23-01, Singapore, 188778, Singapore	1.30032370548539	103.857629361013	2026-05-20 01:00:00	2026-05-20 04:00:00	https://www.eventbrite.sg/e/embracing-asian-family-businesses-tickets-1982938018994	CANCELLED	GOVERNMENT_API	2026-04-06 06:54:10.991	2026-04-06 09:34:55.75	6	5	Rochor
891	Bendemeer Secondary School Concert Band	Join the Bendemeer Secondary School Concert Band for an unforgettable concert experience that bridges generations and genres!	CULTURE	Esplanade Concert Hall	1.2898	103.8553	2026-05-22 19:30:00	2026-05-22 20:30:00	https://www.esplanade.com/whats-on/festivals-and-series/series/limelight/2026/bendemeer-secondary-school-concert-band	PUBLISHED	GOVERNMENT_API	2026-04-06 06:54:15.459	2026-04-06 12:02:15.61	6	8	Singapore River
156	Secrets Of The Streets: Jalan Besar Heritage Tour	Step into a district layered with stories and tradition as we uncover the raw and unfiltered side of Jalan Besar, only for those who dare.  Journey through back-alleys, shophouses and former red-light districts, as we explore how these same spaces have been shaped by those who passed through them, from cultural associations and places of refuge, to age-old trades that still linger in the present.\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $70	CULTURE	CITY SQUARE MALL, 180 KITCHENER ROAD, Singapore 208539	1.31142103107683	103.856624019991	2025-12-13 00:00:00	2026-05-23 00:00:00	https://www.sgculturepass.gov.sg/events/295896?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.493	2026-04-06 08:54:46.821	6	4	Rochor
11	liminal	liminal is a new platform by T.H.E Dance Company that brings together new choreographic works by mid-career artists.  The first edition begins as a triple bill with artists from within T.H.E, featuring resident choreographer Anthea Seah, alongside main company dance artists Fiona Thng and Klievert Jon Mendoza. Each presents a work exploring experiences many of us recognise—care, desire, responsibility, longing and choice.  Anthea Seah’s Ma looks at matrescence—the process of becoming a mother—and how identity shifts across generations as roles evolve and overlap. Fiona Thng’s The Rooms Inside turns inward, reflecting on motherhood as an emotional landscape where tenderness, strength and strain exist side by side. In Laya, Klievert Jon Mendoza explores the pull between desire and freedom, asking what happens when what we long for begins to quietly limit us.  Together, this first edition of liminal brings three mid-career choreographic voices into focus, marking the opening chapter of a 	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-04-03 00:00:00	2026-04-05 00:00:00	https://www.sgculturepass.gov.sg/events/LIMINAL1?lang=en	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.272	2026-04-06 06:51:25.75	6	4	Singapore River
159	Joo Chiat Heritage Trail - Peranakan & more	• Joo Chiat area was part of a coconut plantation zone dotted with attap-roofed kampung houses. named after Chew Joo Chiat, a wealthy landowner  • Area was regarded as an idyllic seaside retreat for the wealthy. Today, it is a repository of Peranakan and Malay culture through its 800+ conserved shophouses.  • We will explore the unique architecture, back alley murals and community institutions of this storied neighbourhood.\nGenres: heritage, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $25	CULTURE	GOLDEN VILLAGE (GV KATONG), 112 EAST COAST ROAD, Singapore 428802	1.30522461599039	103.905101873935	2025-10-20 00:00:00	2026-05-23 00:00:00	https://www.sgculturepass.gov.sg/events/JOOCHIAT?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.497	2026-04-06 08:54:46.824	6	4	Marine Parade
158	Battleships & Bunkers: Sembawang Heritage Tour	A tour only for the brave and bold    Step into a Hidden Heritage mission that blends kampung nostalgia, wartime secrets, and naval intrigue, all in one immersive journey. Battleships & Bunkers transports you to Sembawang, once a thriving coastal enclave for both industry titans and military forces. From the remnants of a bygone seaside mansion to the silent watch of wartime bunkers, this tour invites you to rediscover stories often left out of the history books.    Please refer to Terms and Conditions for Port Access, Meeting Point, Safety Measures & Things To bring, Wet Weather Plan & Late Arrivals, Booking And Payment, Age and Health Requirements, Photo And Video Usage, Liability\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $68	CULTURE	SEMBAWANG STRAITS ESTATE, 12 ANDREWS AVENUE, Singapore 759930	1.45819035550832	103.837512368942	2025-10-26 00:00:00	2026-05-23 00:00:00	https://www.sgculturepass.gov.sg/events/278892?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.496	2026-04-06 08:54:46.823	6	4	Sembawang
887	Day Out! @ Esplanade	Watch, participate, explore! Join us for an exciting full-day programme packed with artful experiences you won’t want to miss!	CULTURE	Various Locations	1.2898	103.8553	2026-05-19 09:30:00	2026-05-19 12:00:00	https://www.esplanade.com/whats-on/festivals-and-series/series/feed-your-imagination/events/day-out-esplanade-2026	PUBLISHED	GOVERNMENT_API	2026-04-06 06:54:15.444	2026-04-06 12:02:15.607	6	8	Singapore River
888	Temasek Wind Ensemble	Embark on a musical adventure with the Temasek Wind Ensemble, journeying through legend, nostalgia, fantasy and fun.	CULTURE	Esplanade Concert Hall	1.2898	103.8553	2026-05-19 19:30:00	2026-05-19 20:30:00	https://www.esplanade.com/whats-on/festivals-and-series/series/limelight/2026/temasek-wind-ensemble	PUBLISHED	GOVERNMENT_API	2026-04-06 06:54:15.448	2026-04-06 12:02:15.607	6	8	Singapore River
889	Victoria Junior College Symphonic Band	Join the Victoria Junior College Symphonic Band for an unforgettable evening of music spanning film soundtracks, musicals and pop hits.	CULTURE	Esplanade Concert Hall	1.2898	103.8553	2026-05-20 19:30:00	2026-05-20 20:30:00	https://www.esplanade.com/whats-on/festivals-and-series/series/limelight/2026/victoria-junior-college-symphonic-band	PUBLISHED	GOVERNMENT_API	2026-04-06 06:54:15.452	2026-04-06 12:02:15.608	6	8	Singapore River
890	Tanjong Katong Girls' School Symphonic Band	The Tanjong Katong Girls’ School Symphonic Band presents an evening of music that celebrates growth, resilience and the joy of making music together.	CULTURE	Esplanade Concert Hall	1.2898	103.8553	2026-05-21 19:30:00	2026-05-21 20:30:00	https://www.esplanade.com/whats-on/festivals-and-series/series/limelight/2026/tanjong-katong-girls-school-symphonic-band	PUBLISHED	GOVERNMENT_API	2026-04-06 06:54:15.456	2026-04-06 12:02:15.609	6	8	Singapore River
892	Dream in Peony Pavilion	Dream in Peony Pavilion: a Surreal Chinese Dance Romance, featuring the Suzhou Song and Dance Theatre and six star dancers.	CULTURE	Esplanade Theatre	1.2898	103.8553	2026-05-22 12:00:00	2026-05-22 14:30:00	https://www.esplanade.com/whats-on/2026/dream-in-peony-pavilion	CANCELLED	GOVERNMENT_API	2026-04-06 06:54:15.464	2026-04-06 09:35:03.588	6	8	Singapore River
163	Young Children's Concert 2026 DiSCOver the Magic of Music with Professor Quek: Musical Weather Forecast!	Greetings Again, Professor!How's the Weather Today? Hello to our young friends! The friendly Professor Quek is back again! This time, Professor Quek will not only share his music with us; he will also be our weatherman! What exactly do Staccato, Legato, Glissando, and Trill mean? What kind of weather do they represent? Let's follow the rhythms of Professor Quek's magic baton and discover more about the world through music\nGenres: music, family-friendly\nCategory: General\nLanguage: Mandarin, English\nPrice: From $19	CULTURE	FORMER SINGAPORE CONFERENCE HALL AND TRADE UNION HOUSE, 7 SHENTON WAY, Singapore 068810	1.27601990655194	103.848835345266	2026-05-23 00:00:00	2026-05-26 00:00:00	https://www.sgculturepass.gov.sg/events/ycc0526?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.503	2026-04-06 08:54:46.829	6	4	Downtown Core
166	Geylang Heritage Trail - CPF (Clans, Prayers, Food)	• Geylang conjures 2 key impressions: red light district and food, but there is more…    • Many are unaware that the shophouses on both sides of this straight road holds one of the largest densest collection of religious, clan associations and non-profit organizations in SG    • We will explore the colourful diversity of the not-yet-gentrified and organic Geylang neighbourhood\nGenres: heritage, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $25	CULTURE	ALJUNIED MRT STATION (EW9), 81 LORONG 25 GEYLANG, Singapore 388310	1.3164326118157	103.882906044385	2025-10-12 00:00:00	2026-05-27 00:00:00	https://www.sgculturepass.gov.sg/events/GEYLANGT?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.507	2026-04-06 08:54:46.833	6	4	Geylang
871	Power Jazz Duo: Astrid & Yuri	Maduro presents an intimate yet dynamic jazz duo, delivering bold interplay, expressive melodies, and refined musical chemistry.	CULTURE	Online	1.3521	103.8198	2026-04-18 12:30:00	2026-04-18 15:30:00	https://www.eventbrite.sg/e/power-jazz-duo-astrid-yuri-tickets-1986081143163	CANCELLED	GOVERNMENT_API	2026-04-05 07:52:08.109	2026-04-06 06:54:10.869	6	5	Bishan
282	Tingkat Painting- Celebrating Heritage through Art & Sustainability	Discover the art of transforming a traditional enamel tiffin carrier in this Tingkat Painting Workshop, where participants customise their own tingkat using acrylic paints and turn an everyday object into a personalised piece of functional art. Guided step by step, participants will learn basic painting techniques such as colour layering, brush control, and simple motif design, with inspiration drawn from floral patterns, Peranakan-inspired motifs, or local food themes. By the end of the session, each participant will bring home a unique, hand-painted and reusable tingkat that celebrates creativity, heritage, and sustainability.  Accessibility options: Wheelchair accessible\nGenres: heritage, visualArts, family-friendly, senior-friendly, accessibility-friendly, couple-friendly\nCategory: General\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $60	CULTURE	FRANKEL ESTATE, 54A BURNFOOT TERRACE, Singapore 459839	1.31271337672563	103.922879517031	2026-03-20 00:00:00	2026-09-13 00:00:00	https://www.sgculturepass.gov.sg/events/662950?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.678	2026-04-06 08:54:46.974	6	4	Bedok
893	Community Gardening	Plant flowers together!	WELLNESS	850 NEW UPPER CHANGI ROAD BEDOK COMMUNITY CENTRE SINGAPORE 467352, Singapore 467352	1.32422448116268	103.936063648371	2026-04-19 00:30:00	2026-04-19 04:00:00	\N	PUBLISHED	USER_GENERATED	2026-04-06 07:25:02.719	2026-04-06 07:25:02.719	5	\N	Bedok
167	Gemstone Chinese Oriental Earrings	Participants will design and craft a pair of elegant earrings inspired by traditional Chinese design motifs using semi-precious gemstones. Through hands-on wire-wrapping techniques, color harmony, and the use of Oriental-inspired charms, participants create accessories that honor Singapore’s rich Chinese heritage.  Accessibility Options: Wheelchair accessible\nGenres: visualArts\nCategory: General\nLanguage: English\nPrice: From $100	CULTURE	JEN SINGAPORE ORCHARDGATEWAY BY SHANGRI-LA, 277 ORCHARD ROAD, Singapore 238858	1.30048912114759	103.839325098352	2025-09-06 00:00:00	2026-05-27 00:00:00	https://www.sgculturepass.gov.sg/events/542984?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.509	2026-04-06 08:54:46.834	6	4	Orchard
165	Kallang Basin Heritage Trail - Live & work along the river	• The name Kallang is a reference to the Orang Biduanda Kallang Orang Laut tribe, who settled in Kallang Basin in the past    • The Kallang River is the longest river in Singapore, our trail transverse upstream, partially along the PCN (Park Connector Network)    • We will revisit the riverine community and activities of the past, such as Kampong Kuchai and Kampong Hock Soon    • We will also visit traditional trades in Geylang Bahru Industrial Estate share about the rubber hub at Kallang Distripark.\nGenres: heritage, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $25	CULTURE	KALLANG MRT STATION (EW10), 5 SIMS AVENUE, Singapore 387405	1.31148890998818	103.871386541754	2025-10-25 00:00:00	2026-05-27 00:00:00	https://www.sgculturepass.gov.sg/events/KALLANGT?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.506	2026-04-06 08:54:46.832	6	4	Kallang
708	Pop BAzooka	Join the graduating class from the BA (Hons) Music programme at LASALLE College of the Arts, University of the Arts Singapore as they perform their original music live!	CULTURE	DBS Foundation Outdoor Theatre at Esplanade	1.2898	103.8553	2026-04-11 18:15:00	2026-04-11 18:45:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/pop-bazooka	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.517	2026-04-06 12:02:15.501	6	8	Singapore River
174	Toa Payoh Heritage Trail - SG’s 1st housing estate	• Toa Payoh, Singapore’s first planned satellite town, holds a rich tapestry of history and heritage    • Once a swampy area home to squatter settlements and farms, it transformed in the 1960s into a model estate showcasing the nation’s public housing success    • Highlights include the iconic Dragon Playground, early HDB flats, and the site of Queen Elizabeth II’s 1972 visit    • The heritage tour through Toa Payoh offers a glimpse into Singapore’s urban development and the everyday lives of its people\nGenres: heritage, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $25	CULTURE	BRADDELL MRT STATION (NS18), 377 LORONG 1 TOA PAYOH, Singapore 319756	1.3404690010277	103.846799083148	2025-11-01 00:00:00	2026-05-29 00:00:00	https://www.sgculturepass.gov.sg/events/TOAPAYOH?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.519	2026-04-06 08:54:46.843	6	4	Toa Payoh
709	múm	Be transported to another realm through the glitchy, atmospheric compositions of Icelandic experimental pop group múm.	CULTURE	Esplanade Annexe Studio	1.2898	103.8553	2026-04-11 20:00:00	2026-04-11 21:15:00	https://www.esplanade.com/whats-on/festivals-and-series/series/mosaic-music-series/mum	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.525	2026-04-06 12:02:15.502	6	8	Singapore River
706	Central Music Club	Join Central Music Club (ITE Central) in a fun, set of familiar pop staples guaranteed to get you singing along!	CULTURE	DBS Foundation Outdoor Theatre at Esplanade	1.2898	103.8553	2026-04-10 19:15:00	2026-04-10 19:45:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/central-music-club	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.5	2026-04-06 12:02:15.497	6	8	Singapore River
19	Adukku Veetu Annasaamy	This project aims to realise a reimagined production of “Adukku Veetu Annasaamy” that consolidates two to three original episodes into a coherent, engaging theatrical experience for today’s audiences. The script is shaped to foreground the core dimensions of engagement that sit at the heart of the series: family bonds tested through conflict and reconciliation, the complex but essential role of relatives embodied by Panjanathan, and the community interactions that unfold in shared spaces such as the void deck, mamak stall, and neighbouring units. These scenes are curated to highlight how humour, misunderstanding and everyday chaos can become catalysts for connection. English subtitles will broaden accessibility and allow younger and non-Tamil-speaking audiences to appreciate the linguistic richness of the work. The production will be professionally directed, featuring actors skilled in the timing and nuance required for 1970s-style Tamil comedy. Authentic set design, wardrobe and props	CULTURE	2 BUKIT MERAH CENTRAL, Singapore 159835	1.28430450353848	103.813742914766	2026-04-11 00:00:00	2026-04-11 00:00:00	https://www.sgculturepass.gov.sg/events/AVAN2026?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.286	2026-04-06 08:54:46.632	6	4	Bukit Merah
171	Batik Painting Workshop	This is a 2-hour batik painting workshop that teaches wax-resist textile art techniques. Participants create their own batik artworks while learning about this UNESCO-recognised intangible cultural heritage. The programme emphasises the meditative aspects of the craft and connects participants to Singapore's multicultural textile heritage through both historical context and practical skill development. All materials provided to make a batik handkerchief.  Accessibility options: Wheelchair accessible\nGenres: heritage, visualArts, family-friendly, senior-friendly, accessibility-friendly\nCategory: TBA\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $46	CULTURE	SCAPE, 2 ORCHARD LINK, Singapore 237978	1.30101095339562	103.835724109292	2026-02-07 00:00:00	2026-05-28 00:00:00	https://www.sgculturepass.gov.sg/events/lite_batikpaintingart1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.515	2026-04-06 08:54:46.839	6	4	Orchard
707	The McNally Abyss	Enter The McNally Abyss: an immersive exploration of sound, navigating through hypnotic aquatic krautrock and drifting ambient textures.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-11 17:45:00	2026-04-11 18:15:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/the-mcnally-abyss	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.507	2026-04-06 12:02:15.499	6	8	Singapore River
710	Romantic Depth, Modern Brilliance	Aristo Sham, winner of Van Cliburn Piano Competition 2025, in solo concert that reveals the piano’s full spectrum through Busoni’s transcriptions and the voice of Brahms.	CULTURE	Esplanade Concert Hall	1.2898	103.8553	2026-04-12 17:00:00	2026-04-12 19:00:00	https://www.esplanade.com/whats-on/2026/romantic-depth-modern-brilliance	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.532	2026-04-06 12:02:15.503	6	8	Singapore River
711	The Piano Kids Piano Ensemble	Watch young performers take the stage with confidence and heart as they bring iconic pieces like William Tell, In the Hall of the Mountain King, and more to life on keyboard and piano.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-12 17:45:00	2026-04-12 18:15:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/the-piano-kids-piano-ensemble	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.539	2026-04-06 12:02:15.505	6	8	Singapore River
180	Hand-on Heritage: Peranakan Beading Experience in Singapore	Step into the colourful world of the Peranakans through the intricate art of beading. In this hands-on workshop, visitors will discover the beauty and symbolism behind kasut manek (beaded slippers) and other traditional beadwork that once adorned Peranakan homes and weddings.\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $85	CULTURE	KATONG ANTIQUE HOUSE SINGAPORE: PERANAKAN HERITAGE, 208 EAST COAST ROAD, Singapore 428907	1.30721890328725	103.907151915476	2025-12-05 00:00:00	2026-05-31 00:00:00	https://www.sgculturepass.gov.sg/events/pk3w1bup1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.528	2026-04-06 08:54:46.856	6	4	Marine Parade
796	Exchange: From Imperial Courts to Padi Fields – Reed-Pipes of Asia	Trace the histories and cultural roles of the khaen and the sheng—two free-reed instruments of the same family but from different geographies.	CULTURE	Esplanade Recital Studio	1.2898	103.8553	2026-05-03 17:00:00	2026-05-03 18:00:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/exchange-from-imperial-courts-to-padi-fields-reed-pipes-of-asia	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.142	2026-04-06 12:02:15.593	6	8	Singapore River
22	Impressivo VI - Celebration	Impressivo VI – Celebration marks a major milestone as Authentico Wind Ensemble (AWE) celebrates its 10th anniversary with its annual flagship wind ensemble concert. Now in its sixth edition, the Impressivo series showcases AWE’s artistic growth and commitment to presenting engaging, high-quality symphonic band repertoire.  Founded with the mission to bring music to the community and the community to music, AWE brings together musicians from diverse backgrounds, united by a shared passion for music-making and community outreach.  This special concert will also feature the Jurong West Secondary School Concert Band as guest performers, continuing AWE’s tradition of supporting neighbourhood school bands by providing young musicians with the opportunity to perform in a professional concert setting.  Designed for audiences of all ages, Impressivo VI – Celebration promises an evening of vibrant music, collaboration, and community spirit — a joyful reflection on AWE’s journey over the past de	CULTURE	SOTA THEATRE & HALL, 1 ZUBIR SAID DRIVE, Singapore 227968	1.2993513904547	103.848674513968	2026-04-12 00:00:00	2026-04-12 00:00:00	https://www.sgculturepass.gov.sg/events/AWE10YRS?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.29	2026-04-06 08:54:46.639	6	4	Museum
181	Heritage exploration & food sampling	4-hour heritage walking tour in Singapore, covering Chinatown, Kampong Glam, and Little India, with food sampling along the way.\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $100	CULTURE	BUGIS MRT STATION (EW12), 220 VICTORIA STREET, Singapore 188022	1.30046508509717	103.855706730933	2025-09-01 00:00:00	2026-05-31 00:00:00	https://www.sgculturepass.gov.sg/events/571915?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.529	2026-04-06 08:54:46.857	6	4	Rochor
183	Savouring Chinatown: Art, Heritage & River Views	Explore a rich blend of culture and history on a guided walk through Singapore’s Chinatown Discover street murals by renowned artist Yip Yew Chong, depicting everyday life in 1960s Singapore Visit two of Chinatown’s most iconic temples, including the Thian Hock Keng and the Buddha Tooth Relic Temple Stroll through charming heritage streets and colorful shophouses, with plenty of hidden gems and Instagram-worthy moments along the way\nGenres: heritage, family-friendly\nCategory: General\nLanguage: English\nPrice: From $100	CULTURE	CHINATOWN MRT STATION (NE4), 151 NEW BRIDGE ROAD, Singapore 059443	1.28435959278583	103.843426681863	2025-09-01 00:00:00	2026-05-31 00:00:00	https://www.sgculturepass.gov.sg/events/535650?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.532	2026-04-06 08:54:46.859	6	4	Outram
794	Sacred Organ Works with Pieter van Dijk	From Baroque to the Romantic, join Pieter van Dijk as he travels back centuries to illuminate the organ’s sacred heart.	CULTURE	Esplanade Concert Hall	1.2898	103.8553	2026-05-03 14:30:00	2026-05-03 15:30:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/sacred-organ-works-with-pieter-van-dijk	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.126	2026-04-06 12:02:15.592	6	8	Singapore River
795	The Art of Chant: Chinese Buddhist Sutras	Listen as time dissolves into chant. Join in reflection through these Buddhist rituals of devotion, impermanence, and mindfulness.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-05-03 16:00:00	2026-05-03 16:30:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/the-art-of-chant-chinese-buddhist-sutras	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.134	2026-04-06 12:02:15.593	6	8	Singapore River
34	Bookbinding Workshops by Based Book Arts / -Long Stitch Binding	During this 3-hour workshop, participants will get to learn basic bookbinding skills and how to handcraft a book using the long stitch binding technique.  Participants will be able to customise their books by choosing from blank and/or dotted grid pages and a variety of colours for the cover and thread.  Bring home the finished product and use it as a notebook, sketchbook or gift it to a loved one.  All materials and tools provided.  No experience needed.  Limited to 7 people per session.  Book size 150mm x 198mm 160 pages  Paper Cover: 300gsm Pages: 100gsm Acid-free Fountain pen friendly  Venue Based Book Arts Work + Store Building  71 Lor 23 Geylang, #03-15, Singapore 388386  Direction We are just a 3-minute walk from Aljunied MRT Station, Exit B. After exiting, cross the overhead bridge and you will find us on the opposite side - grey building. Please arrive 10 minutes before the workshop starts and wait at the lift lobby, as an access card is required to use the lift. We’ll come do	CULTURE	WORK + STORE (71G), 71 LORONG 23 GEYLANG, Singapore 388386	1.31626755493137	103.880856083232	2025-09-11 00:00:00	2026-04-14 00:00:00	https://www.sgculturepass.gov.sg/events/570841?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.307	2026-04-06 08:54:46.659	6	4	Kallang
52	Kahchun Wong’s Pictures at an Exhibition	The SSO is joined by musicians of the Singapore Chinese Orchestra as Singaporean conductor Kahchun Wong presents his orchestration of Mussorgsky’s Pictures at an Exhibition for symphony orchestra with five traditional Chinese instruments, the dizi (笛子 bamboo flute), erhu (二胡 two-string fiddle), yangqin (扬琴 hammered dulcimer), pipa (琵琶 Chinese lute) and percussion.This impressive programme also features Cambodian-American composer Chinary Ung’s strikingly imposing Water Rings, showcasing his multi-textured synthesis of Cambodian musical tradition and symphony orchestra to grand effect. And what better way to pair this than with the SSO’s signature piece, Debussy’s evocation of the sea, La Mer.   FEATURING Singapore Symphony Orchestra / Kahchun Wong, conductor / Musicians of the Singapore Chinese Orchestra / Benjamin Boo, percussion / Lee Jun Cheng, dizi / Ma Huan, yangqin / Tan Manman, erhu / Wang Siyuan, pipa  PROGRAMME CHINARY UNG Water Rings: Overture  DEBUSSY La Mer  MUSSORGSKY Pict	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-04-24 00:00:00	2026-04-24 00:00:00	https://www.sgculturepass.gov.sg/events/SOT2617-1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.333	2026-04-06 08:54:46.686	6	4	Singapore River
35	Bookbinding Workshops by Based Book Arts /  French Link Stitch and Coptic Binding	During this 3.5-hour workshop, participants will get to learn basic bookbinding skills and how to handcraft an exposed spine book using 3 different stitches - french link stitch, link stitch and kettle stitch.  Participants will be able to customise their books by choosing from blank and/or dotted grid pages and a variety of colours for the cover and thread.  Bring home the finished product and use it as a notebook, sketchbook or gift it to a loved one.  All materials and tools provided.  No experience needed.  Limited to 7 people per session.  Book Size 150mm x 198mm 128 pages  Paper Cover: 300gsm Pages: 100gsm Acid-free Fountain pen friendly  Venue Based Book Arts Work + Store Building  71 Lor 23 Geylang, #03-15, Singapore 388386  Direction We are just a 3-minute walk from Aljunied MRT Station, Exit B. After exiting, cross the overhead bridge and you will find us on the opposite side - grey building. Please arrive 10 minutes before the workshop starts and wait at the lift lobby, as a	CULTURE	WORK + STORE (71G), 71 LORONG 23 GEYLANG, Singapore 388386	1.31626755493137	103.880856083232	2025-09-04 00:00:00	2026-04-14 00:00:00	https://www.sgculturepass.gov.sg/events/570843?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.308	2026-04-06 08:54:46.661	6	4	Kallang
233	Xplore SG Peranakan Experience Walking Tour	Reimagine the old-world charm of a Baba and Nyonya of Singapore – step into a world where tradition, colour, flavour, and elegance come alive.  On this journey through Joo Chiat and Katong, you won’t just see heritage shophouses or taste Peranakan cuisine – you’ll walk the very streets where Peranakan families lived, try on the clothes they once wore, and savour the flavours that defined their celebrations. Guided by an expert storyteller, this tour brings the vibrant Peranakan world to life, sharing history, anecdotes, and insider secrets along the way.\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $50	CULTURE	MARINE PARADE MRT STATION (TE26), 101 MARINE PARADE ROAD, Singapore 449971	1.30261163483383	103.904983086812	2025-12-24 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/302303?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.605	2026-04-06 08:54:46.923	6	4	Marine Parade
33	Bookbinding Workshops by Based Book Arts / Japanese Stab Binding	Since its first appearance in the fourteenth century, Japanese Stab Binding has remained the most typical Japanese style binding even until today. It is a simple but strong binding that allows you to bind multiple one-sided printed sheets without showing any blank pages. This unique thread sewn technique offers a variety of opportunities for creative design, including the use of different papers and coloured threads.  During this 3.5-hour workshop, participants will get to learn basic bookbinding skills and 4 variations of Japanese Stab Binding - 4-Hole, Hemp Leaf, Noble and Tortoise Shell.  Participants will get to choose from a variety of colours for the cover and thread.  Bring home 4 finished products and use them as notebooks, sketchbooks or gift them to a loved one.  All materials and tools provided.  No experience needed.  Limited to 6 people per session.  Book size 150mm x 198mm 30 pages  Paper Cover: 300gsm Pages: 80gsm Acid-free Fountain pen friendly  Venue Based Book Arts Wo	CULTURE	WORK + STORE (71G), 71 LORONG 23 GEYLANG, Singapore 388386	1.31626755493137	103.880856083232	2025-09-13 00:00:00	2026-04-14 00:00:00	https://www.sgculturepass.gov.sg/events/570840?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.306	2026-04-06 08:54:46.658	6	4	Kallang
717	Forged on Strings	Students from Musox School of Music Crafters and Victoria Junior College Strings Ensemble unite for a performance that celebrates music-making in its purest form.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-15 18:45:00	2026-04-15 19:15:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/forged-on-strings	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.579	2026-04-06 12:02:15.513	6	8	Singapore River
718	The Jesus and Mary Chain	Noise-pop pioneers The Jesus and Mary Chain make their way back to Singapore after 14 years.	CULTURE	Esplanade Concert Hall	1.2898	103.8553	2026-04-15 20:00:00	2026-04-15 21:30:00	https://www.esplanade.com/whats-on/festivals-and-series/series/mosaic-music-series/the-jesus-and-mary-chain	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.586	2026-04-06 12:02:15.514	6	8	Singapore River
719	The Visual Voice: Nonverbal Techniques for Compelling Stories	Discover the craft of creating and presenting non-verbal stories from Ria, director of Papermoon Puppet Theatre.	CULTURE	Esplanade Rehearsal Studio (Meeting Point: Theatre Studio, Level 4, 15mins before start time)	1.2898	103.8553	2026-04-16 14:00:00	2026-04-16 15:30:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/the-visual-voice-nonverbal-techniques-for-compelling-stories	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.592	2026-04-06 12:02:15.515	6	8	Singapore River
713	Unplugged Session with Putri Emily and Moses Keelan	Two voices, one guitar—calm acoustic melodies that slow time and soothe hearts, filling the Concourse with gentle warmth.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-13 18:45:00	2026-04-13 19:15:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/unplugged-session-with-putri-emily-and-moses-keelan	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.553	2026-04-06 12:02:15.508	6	8	Singapore River
714	Ang Mo Kio Secondary School Concert Band	Go on a musical journey across cultures and genres with the Ang Mo Kio Secondary School Concert Band.	CULTURE	Esplanade Concert Hall	1.2898	103.8553	2026-04-13 19:30:00	2026-04-13 20:30:00	https://www.esplanade.com/whats-on/festivals-and-series/series/limelight/2026/ang-mo-kio-secondary-school-concert-band	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.56	2026-04-06 12:02:15.509	6	8	Singapore River
715	Crest of the Wave: A Choral Horizon	Journey across cultures and eras with Pasir Ris Crest Secondary School Choir in a vibrant celebration of folk songs and Singaporean melodies.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-14 18:45:00	2026-04-14 19:15:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/crest-of-the-wave-a-choral-horizon	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.567	2026-04-06 12:02:15.51	6	8	Singapore River
716	St. Andrew's School (Secondary) Concert Band	Experience the expressive range and storytelling of St. Andrew’s School (Secondary) Concert Band through an expansive repertoire.	CULTURE	Esplanade Concert Hall	1.2898	103.8553	2026-04-14 19:30:00	2026-04-14 20:30:00	https://www.esplanade.com/whats-on/festivals-and-series/series/limelight/2026/st-andrews-school-secondary-concert-band	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.573	2026-04-06 12:02:15.512	6	8	Singapore River
39	Hot Girls Have Stomach Issues AFTERIMAGE Book Launch	How do we sit with the parts of ourselves we’ve kept hidden at the table?  Join us for the launch of Hot Girls Have Stomach Issues, the debut poetry collection by Kimberley Chia Qin. These poems explore the thresholds between girlhood and womanhood, the inheritances that shape us, and the courage it takes to live with—and thrive alongside—our histories.  The evening features poetry, movement and collaborative performances with guests Laura Jane Lee and Paper & Noma, where love, belonging and grief are witnessed and transformed.  Event Details    Date: 18 April 2026    Time: 7:15–8:15pm (doors open 7:00pm)    Location: Dance Nucleus, 90 Goodman Rd, Block M #02-53, Singapore 439053  ✨ Copies of Hot Girls Have Stomach Issues will be available at a 10% launch discount (cashless payment only).    Eligible for SG Culture Pass credits.  About the Collection Why do we love the way we do? Kimberley Chia Qin’s debut collection explores this question through girls coming into womanhood and the me	CULTURE	GOODMAN ARTS CENTRE (AMPHITHEATRE), 90 GOODMAN ROAD, Singapore 439053	1.30461117676514	103.88479630894	2026-04-18 00:00:00	2026-04-18 00:00:00	https://www.sgculturepass.gov.sg/events/lite_hotgirlshavestomachissues2026?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.314	2026-04-06 08:54:46.666	6	4	Kallang
217	Inked Heritage: Discovering Chinese Calligraphy	Discover its history and cultural role in Singapore, from ancestral halls to festive couplets with a 1.5-hour hands-on workshop exploring the timeless art of Chinese calligraphy.  Guided by experienced instructors, participants will learn the philosophy behind brush and ink, practise foundational strokes, and create a personal calligraphy piece while experiencing the meditative beauty of this heritage craft.  Brought to you by Trendsen Cultural Enterprise. Use your **$100 SG Culture Pass credits** for this workshop.  Note: The workshop will be conducted either at Arts Resource Hub @ 42 Waterloo Street or a classroom at Waterloo Centre. Both locations are located within 3 mins walk from Bras Basah MRT Station Exit E and 5 mins walk from Bencoolen MRT Station Exit B. Participants will receive an email with the exact location at least three days before the workshop.\nGenres: visualArts\nCategory: General\nLanguage: English, Mandarin\nPrice: From $48	CULTURE	42 WATERLOO STREET, Singapore 187951	1.29839675246549	103.850923236615	2026-01-04 00:00:00	2026-06-27 00:00:00	https://www.sgculturepass.gov.sg/events/600909?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.582	2026-04-06 08:54:46.899	6	4	Museum
227	The Northern Straits: A Coastal Maritime Heritage Tour	Step away from the city's modern skyline and discover the hidden maritime history of Singapore’s northern coastline. This immersive 3-hour boat expedition takes you through the heart of the Johor Strait to explore the stories that shaped a nation. From British naval strategy to indigenous roots, you will experience a side of the island rarely seen by many travelers.  Cruise past the historic Sembawang Naval Base and marvel at the massive King George VI dry dock while hearing tales of World War II. You will also navigate the serene mangroves of Pulau Seletar to learn about the seafaring 'Orang Seletar' tribes and their traditional customs. This journey offers a unique blend of cultural heritage and scenic coastal views that provide a profound look at Singapore's soul.  Accessibility options: Relaxed performance\nGenres: heritage, family-friendly, senior-friendly, accessibility-friendly, couple-friendly\nCategory: General\nLanguage: English\nAccessibility: Relaxed performance\nPrice: From $10	CULTURE	SAF YACHT CLUB, 43 ADMIRALTY ROAD WEST, Singapore 759962	1.46939362342681	103.820379456214	2026-03-11 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/prrgkr7dp?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.597	2026-04-06 08:54:46.917	6	4	Sembawang
208	LEARN IMPROV TODAY! Improv Taster Sessions	In our regular 'LIT! Taster Sessions', we offer a fun, no-pressure trial session to try out improv! Explore what spontaneous storytelling is like, & why they're just as useful in daily life as they are on stage. No background in theatre and performance needed!\nGenres: theatre\nCategory: Advisory\nLanguage: English\nPrice: From $20	CULTURE	PEK CHUAN BUILDING, 116 LAVENDER STREET, Singapore 338730	1.31189484266367	103.862362684962	2025-09-01 00:00:00	2026-07-01 00:00:00	https://www.sgculturepass.gov.sg/events/IMPROFUN?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.569	2026-04-06 08:54:46.943	6	4	Kallang
76	DJ Introductory Workshop	Join us for a dynamic 1-hour DJ Workshop designed to introduce beginners to the fundamentals of DJing. This engaging session kicks off with a warm welcome and an overview of the workshop objectives, led by one of the experienced instructors DJ Cherish, DJ Jerms, and DJ Raw. Participants will gain hands-on knowledge of basic DJ equipment and sound setup, along with essential safety tips. The course also covers the core concepts of BPM and barring, providing a solid understanding of beat matching. Through guided practice, attendees will have the opportunity to apply their skills with instructor support. The session concludes with a live demonstration and a Q&A segment, ensuring all your questions are answered. Whether you're just starting out or curious about DJing, this workshop offers a comprehensive introduction to ignite your passion for music mixing.\nGenres: music\nCategory: TBA\nLanguage: English\nPrice: From $94	CULTURE	KAPO FACTORY BUILDING, 80 PLAYFAIR ROAD, Singapore 367998	1.33700785867103	103.88643482024	2025-11-02 00:00:00	2026-04-26 00:00:00	https://www.sgculturepass.gov.sg/events/lite_pandemicdjintroductory2025?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.367	2026-04-06 08:54:46.719	6	4	Geylang
54	Nanyang Tea Experiential Tour (April 2026)	Discover the rich history and craftsmanship behind one of Singapore’s oldest tea merchants in this immersive heritage tour.  Guests will be warmly welcomed with a brief introduction to Pek Sin Choon’s legacy and its deep connection to local cultureand cuisine. The experience includes storytelling sessions about the founder’s journey and the design philosophy behind its distinctive teas. Participants will also enjoy a behind-the-scenes look at traditional tea blending and roasting techniques in the miniproduction area. Back at the shop, guests will try their hand at traditional tea wrapping and bring home their personally wrapped tea. The tour concludes with a demonstration of basic tea brewing using both modern and traditional methods, followed by an engaging Q&A session. This tour offers a unique blend of heritage, hands-on experience, and tea appreciation.\nGenres: heritage\nCategory: TBA\nLanguage: English\nPrice: From $37	CULTURE	KRETA AYER CONSERVATION AREA, 36A MOSQUE STREET, Singapore 059514	1.28375624003915	103.845141889211	2026-04-10 00:00:00	2026-04-24 00:00:00	https://www.sgculturepass.gov.sg/events/lite_nyttour4?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.336	2026-04-06 08:54:46.689	6	4	Singapore River
211	Singapore River Sunset Cruise	Experience the heart of Singapore’s history and transformation on the Singapore River Sunset Boat Tour. This guided programme takes participants on a captivating journey along the historic Singapore River and into Marina Bay. Along the way, hear stories about Singapore’s evolution from a bustling colonial port to a modern global city. The riverbanks are lined with iconic monuments, shophouses, bridges, and cultural institutions that together tell the story of trade, immigration, urban planning, and civic life in Singapore.\nGenres: heritage, family-friendly\nCategory: General\nLanguage: English\nPrice: From $60	CULTURE	EMBASSY OF THE ARAB REPUBLIC OF EGYPT, 8 EU TONG SEN STREET, Singapore 059818	1.28895619990225	103.846796243026	2025-09-06 00:00:00	2026-06-25 00:00:00	https://www.sgculturepass.gov.sg/events/564717?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.573	2026-04-06 08:54:46.892	6	4	Singapore River
215	Batik on Woodenware	Experience a hands-on introduction to the art of batik in this guided woodenware workshop. You’ll begin with a simple overview of what batik is, how it’s traditionally made, and its cultural significance. Next, you’ll choose from provided design templates and sketch your chosen pattern onto your wooden piece. You’ll then learn how to apply hot wax using a tjanting, creating the classic batik resist effect. After waxing, you’ll add colours using dyes and watch your design develop. Once the colours set, the wax is removed to reveal your completed artwork. At the end of the session, you’ll bring home a personalised wooden batik item that you created from start to finish\nGenres: heritage, visualArts\nCategory: General\nLanguage: English\nPrice: From $85	CULTURE	KAMPONG GLAM CONSERVATION AREA, 730 NORTH BRIDGE ROAD, Singapore 198698	1.30274045226321	103.85910255979	2026-02-07 00:00:00	2026-06-27 00:00:00	https://www.sgculturepass.gov.sg/events/188419?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.579	2026-04-06 08:54:46.897	6	4	Rochor
612	How to Do a Venture Capital Financing	The speaker will discuss how to do a venture capital financing.	CULTURE	Online	1.3521	103.8198	2026-05-14 16:00:00	2026-05-14 17:30:00	https://www.eventbrite.ca/e/how-to-do-a-venture-capital-financing-tickets-812165377507	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:18.682	2026-04-06 07:36:42.556	6	5	Bishan
63	Orchids & Our Heritage: A Singapore Story	Explore the cultural and historical significance of orchids in Singapore    Understand Singapore’s unique orchid hybridization and naming tradition    Learn hands-on skills on pollination and how to create your own hybrid    Foster appreciation of orchids as living heritage with handicraft on preserved orchid souvenir...make your own orchid bracelet, necklace!\nGenres: heritage, family-friendly, senior-friendly\nCategory: Advisory\nLanguage: English\nPrice: From $94	CULTURE	70 JALAN LEKAR, Singapore 698949	1.38468245528362	103.724641249895	2026-03-14 00:00:00	2026-04-25 00:00:00	https://www.sgculturepass.gov.sg/events/lite_woonleng2025?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.348	2026-04-06 08:54:46.703	6	4	Tengah
651	Demon Slayer: Kimetsu no Yaiba Total Concentration Exhibition in SINGAPORE	Step into the story, relive legendary batters, and awaken your Total Concentration!	CULTURE	Former Sports Hub Library	1.3028	103.8752	2026-01-24 00:00:00	2027-04-04 07:13:21.375	https://www.thekallang.com.sg/events/demon-slayer-kimetsu-no-yaiba-total-concentration-exhibition-singapore	PUBLISHED	GOVERNMENT_API	2026-04-04 07:13:21.376	2026-04-06 12:02:06.209	6	7	Kallang
67	Crafting Moments: The Art of Letterpress	Get an exclusive behind-the-scenes look at The Gentlemen’s Press with our Studio Visit & Walkthrough Experience. This guided verbal tour will take you through our creative process, giving you insight into how our beautiful stationery and prints are made.During this intimate session, you'll be walked through the different machines and techniques that make our work unique. From our iconic letterpress to foil stamping, embossing, die-cutting, and more, our team will explain the artistry and craftsmanship behind every print. It’s the perfect opportunity to discover how our pieces come to life.What’s Included:A 1.5 hour personalised, guided walk-through of our studioIn-depth explanations of our machines and print techniquesThe chance to ask questions and get insight into the printing processAll participants of the studio visit will receive a small gift token - a little keepsake to remember your time with us.Book your visit today and see where the magic happens!\nGenres: heritage\nCategory: Ge	CULTURE	CIDECO INDUSTRIAL COMPLEX, 50 GENTING LANE, Singapore 349558	1.3275523691803	103.87369736019	2025-09-01 00:00:00	2026-04-25 00:00:00	https://www.sgculturepass.gov.sg/events/lite_tgpstudiovisit0702?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.354	2026-04-06 08:54:46.71	6	4	Kallang
213	Potong Pasir Heritage Trail - From kampung to HDB	The name Potong Pasir or “cut sand” was derived from the sand quarries that were there from 1910 to 1937. It housed villages and farms for Chinese, Malay and Indian families till the 1970s when it was developed into the current housing estate characterised by the slanted roof blocks. We will trace Singapore's living history through the development of a rustic village to the modern-living Potong Pasir town Explore themes of rural-urban transition, evolution of Kallang River and traces the changes at this 3.5 milestone region of Upper Serangoon Road.\nGenres: heritage, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $25	CULTURE	POTONG PASIR MRT STATION (NE10), 55 UPPER SERANGOON ROAD, Singapore 347694	1.33137949021368	103.869055656782	2025-09-27 00:00:00	2026-06-26 00:00:00	https://www.sgculturepass.gov.sg/events/PPHTRAIL?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.576	2026-04-06 08:54:46.895	6	4	Toa Payoh
221	Old Schools & Churches Heritage Trail: Tracing the footsteps of pioneers who started them	• Developed with funding from MCCY’s Community Integration Fund (CIF) in 2020, named Christian Heritage Trail   • Features origin stories of Christian & Catholic churches and schools in the Bras Basah Bugis precinct  • Trace the footsteps of missionaries who came to serve the education, social, and spiritual needs of the fledgling colony in the 19th century  • Non-proselytising and serves to present a historical account of Christian development in Singapore to participants of all races and religions, to promote understanding and meaningful dialogue.\nGenres: heritage, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $20	CULTURE	INSTITUTE OF CONTEMPORARY ARTS, 1 MCNALLY STREET, Singapore 187940	1.30281272179086	103.851686608385	2025-10-18 00:00:00	2026-06-29 00:00:00	https://www.sgculturepass.gov.sg/events/SHCHURCH?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.588	2026-04-06 08:54:46.91	6	4	Rochor
73	Secondary: The Musical by Checkpoint Theatre	Winner of Production of Year at the 2025 ST Life Theatre Awards, SECONDARY: THE MUSICAL returns in April! Praised for its “stunning cast, script and music” (The Straits Times), playwright-composer weish’s “astonishing magnum opus” (Jom Media) is a must-watch for everyone in Singapore.  Delve into the vibrant world of Huxley Secondary School alongside young teacher Lilin as she tries her best to make it through just one more school term. With the pressures of Singapore’s education system intensifying the complex lives of both students and teachers, can any of them survive unscathed? Shaped and brought to vivid life by the sure hand of acclaimed director-dramaturg Huzir Sulaiman, this powerful work forges a contemporary landscape of storytelling unlike any other musical.  Monumental in its impact on all fronts, SECONDARY: THE MUSICAL earned six nominations at the 2025 ST Life Theatre Awards, including Best Original Script for weish, Best Director for Huzir Sulaiman, Best Costume for Max 	CULTURE	VICTORIA THEATRE, 9 EMPRESS PLACE, Singapore 179556	1.28837880986783	103.85164931096	2026-04-09 00:00:00	2026-04-26 00:00:00	https://www.sgculturepass.gov.sg/events/STM26CPT?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.363	2026-04-06 08:54:46.717	6	4	Singapore River
90	This Is Home - Voice & Keyboard Playing For Beginners @ Tampines Plaza 2	Voices & Keys is a 90-minute beginner-friendly workshop where participants discover the joy of music through keyboard and singing. Guided step by step, they will learn simple keyboard chords and vocal warm-up techniques, then combine both to perform Singapore’s iconic song “Home” by Kit Chan. Designed for all ages and backgrounds, the session nurtures confidence, self-expression, and collaboration in a supportive setting. With all instruments provided, participants will leave inspired by the shared experience of making music and celebrating national pride together.\nGenres: music\nCategory: TBA\nLanguage: English\nPrice: From $100	CULTURE	LEARNING KIDZ ACADEMY PTE. LTD., 5 TAMPINES CENTRAL 1, Singapore 529541	1.35316637447594	103.942688326666	2026-02-12 00:00:00	2026-04-30 00:00:00	https://www.sgculturepass.gov.sg/events/lite_believermusicvoiceandkeys0101afeb2026?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.387	2026-04-06 08:54:46.733	6	4	Tampines
222	Batik Painting and the Peranakan Story	An immersive cultural workshop that explores the rich tapestry of Peranakan identity through the art of batik painting. Participants will discover how batik—long associated with the Malay world—was adopted, adapted, and elevated by the Peranakan Chinese community into an art form reflecting both heritage and hybridity. Participants will learn about Peranakan batiks from Pekalongan, renowned in the 19th and early 20th centuries for its exquisitely hand-drawn batiks tailored specifically to the tastes of wealthy Nyonyas\nGenres: heritage, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $100	CULTURE	283 JOO CHIAT ROAD, Singapore 427537	1.31010196968724	103.902111041008	2026-04-11 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/619864?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.589	2026-04-06 08:54:46.911	6	4	Marine Parade
652	FIBA 3x3 Asia Cup 2026	Secure your seat for the ultimate basketball showdown as Asia’s top stars tear up the court at the FIBA 3x3 Asia Cup! Get your tickets now!	SPORTS	OCBC Square	1.3028	103.8752	2026-04-01 00:00:00	2027-04-04 07:13:21.383	https://www.thekallang.com.sg/events/fiba-3x3-asia-cup-26	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:21.384	2026-04-06 06:54:13.509	6	7	Kallang
653	GEORGE LAM & SALLY YEH “WE ARE ONE” WORLD TOUR CONCERT IN SINGAPORE	When two legendary stars of the Chinese music scene, George Lam and Sally Yeh, reunite after 28 years, this “BAK TOW DO LOE” concert will be a historic collaboration that will bring fans to tears! This isn't just a music event; it's a “supreme collaboration” from two iconic singers dedicated to an era!	CULTURE	Singapore Indoor Stadium	1.3028	103.8752	2026-04-04 00:00:00	2027-04-04 07:13:21.39	https://www.thekallang.com.sg/events/george-lam-sally-yeh-we-are-one-world-tour-concert-singapore	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:21.39	2026-04-05 12:29:37.34	6	7	Kallang
330	Namhwa1225	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.411	2027-04-03 03:00:21.411	https://www.sgculturepass.gov.sg/events/namhwa1225?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.411	2026-04-05 12:29:37.343	6	4	Bishan
342	545415	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.441	2027-04-03 03:00:21.441	https://www.sgculturepass.gov.sg/events/545415?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.441	2026-04-05 12:29:37.342	6	4	Bishan
83	Heritage in a Cup	Celebrate Singapore’s rich culture through clay! In this hands-on workshop, you’ll learn how to throw and paint your own kopi-style cup with iconic local themes, from hawker delights to nostalgic patterns. Perfect for beginners and a great bonding activity for families, couples, or friends. Come create a piece of functional art filled with stories and heart.\nGenres: heritage, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $79	CULTURE	LTC BUILDING C, 14 ARUMUGAM ROAD, Singapore 409959	1.32464978826302	103.891718626294	2025-09-06 00:00:00	2026-04-28 00:00:00	https://www.sgculturepass.gov.sg/events/lite_heritageinacup2025?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.377	2026-04-06 08:54:46.724	6	4	Geylang
334	Syndrome0825	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.42	2027-04-03 03:00:21.42	https://www.sgculturepass.gov.sg/events/syndrome0825?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.421	2026-04-05 12:29:37.346	6	4	Bishan
343	SRTFRPMP	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.445	2027-04-03 03:00:21.445	https://www.sgculturepass.gov.sg/events/SRTFRPMP?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.446	2026-04-05 12:29:37.346	6	4	Bishan
229	Heritage in Action: The Intan’s Children Peranakan Adventure	Step into Singapore’s first and only Peranakan-themed indoor playground. Discover heritage through folktales, hands-on creativity and playful exploration. Introduces children to Baba & Nyonya culture in a fun, engaging and safe environment.  Accessibility Options: Wheelchair accessible\nGenres: heritage, family-friendly, accessibility-friendly\nCategory: General\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $32.7	CULTURE	HOMETEAMNS KHATIB, 2 YISHUN WALK, Singapore 767944	1.41470892392505	103.831102367478	2026-02-03 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/627242?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.599	2026-04-06 08:54:46.919	6	4	Yishun
344	P7ysmvxsf	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.449	2027-04-03 03:00:21.449	https://www.sgculturepass.gov.sg/events/p7ysmvxsf?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.45	2026-04-05 12:29:37.347	6	4	Bishan
345	P7futsy1f	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.454	2027-04-03 03:00:21.454	https://www.sgculturepass.gov.sg/events/p7futsy1f?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.455	2026-04-05 12:29:37.347	6	4	Bishan
346	Riding1225	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.459	2027-04-03 03:00:21.459	https://www.sgculturepass.gov.sg/events/riding1225?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.46	2026-04-05 12:29:37.348	6	4	Bishan
349	FALL2025	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.465	2027-04-03 03:00:21.465	https://www.sgculturepass.gov.sg/events/FALL2025?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.466	2026-04-05 12:29:37.349	6	4	Bishan
350	EXT2604 1b	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.47	2027-04-03 03:00:21.47	https://www.sgculturepass.gov.sg/events/EXT2604-1b?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.471	2026-04-05 12:29:37.349	6	4	Bishan
655	FIBA 3x3 World Cup Qualifier 2026	This April, Singapore hosts the FIBA 3x3 World Cup Qualifier 2026 on 11–12 April 2026, bringing the intensity and global spotlight of 3x3 basketball to The Kallang.	SPORTS	OCBC Square	1.3028	103.8752	2026-04-11 00:00:00	2027-04-04 07:13:21.405	https://www.thekallang.com.sg/events/fiba3x3-wcq2026	PUBLISHED	GOVERNMENT_API	2026-04-04 07:13:21.406	2026-04-06 12:02:06.216	6	7	Kallang
335	CONTNUUM	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.422	2027-04-03 03:00:21.422	https://www.sgculturepass.gov.sg/events/CONTNUUM?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.423	2026-04-05 12:29:37.351	6	4	Bishan
336	564653	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.426	2027-04-03 03:00:21.426	https://www.sgculturepass.gov.sg/events/564653?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.426	2026-04-05 12:29:37.351	6	4	Bishan
337	8POINTE4	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.43	2027-04-03 03:00:21.43	https://www.sgculturepass.gov.sg/events/8POINTE4?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.431	2026-04-05 12:29:37.352	6	4	Bishan
338	405254	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.433	2027-04-03 03:00:21.433	https://www.sgculturepass.gov.sg/events/405254?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.434	2026-04-05 12:29:37.352	6	4	Bishan
340	Crossover1225	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.437	2027-04-03 03:00:21.437	https://www.sgculturepass.gov.sg/events/crossover1225?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.438	2026-04-05 12:29:37.353	6	4	Bishan
341	Lite Abstractpainting3	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.439	2027-04-03 03:00:21.439	https://www.sgculturepass.gov.sg/events/lite_abstractpainting3?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.439	2026-04-05 12:29:37.353	6	4	Bishan
331	Stpi0126	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.413	2027-04-03 03:00:21.413	https://www.sgculturepass.gov.sg/events/stpi0126?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.414	2026-04-05 12:29:37.344	6	4	Bishan
332	278637	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.415	2027-04-03 03:00:21.415	https://www.sgculturepass.gov.sg/events/278637?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.416	2026-04-05 12:29:37.345	6	4	Bishan
333	Sgiff2025 Amoeba	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.417	2027-04-03 03:00:21.417	https://www.sgculturepass.gov.sg/events/sgiff2025-amoeba?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.418	2026-04-05 12:29:37.346	6	4	Bishan
347	1P26C1AA	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.461	2027-04-03 03:00:21.461	https://www.sgculturepass.gov.sg/events/1P26C1AA?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.462	2026-04-05 12:29:37.348	6	4	Bishan
351	302315	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.473	2027-04-03 03:00:21.473	https://www.sgculturepass.gov.sg/events/302315?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.473	2026-04-05 12:29:37.355	6	4	Bishan
352	Lite Rhbr2026	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.478	2027-04-03 03:00:21.478	https://www.sgculturepass.gov.sg/events/lite_rhbr2026?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.478	2026-04-05 12:29:37.355	6	4	Bishan
353	Lite Drawingcollagenature3	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.485	2027-04-03 03:00:21.485	https://www.sgculturepass.gov.sg/events/lite_drawingcollagenature3?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.485	2026-04-05 12:29:37.356	6	4	Bishan
355	SOT2602 2	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.494	2027-04-03 03:00:21.494	https://www.sgculturepass.gov.sg/events/SOT2602-2?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.495	2026-04-05 12:29:37.357	6	4	Bishan
356	JOYFULME	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.497	2027-04-03 03:00:21.497	https://www.sgculturepass.gov.sg/events/JOYFULME?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.498	2026-04-05 12:29:37.358	6	4	Bishan
234	Xplore SG Walking Tour	Step into the past and present with the Xplore SG Walking Tour (3 Hours) — a specially curated journey for locals to rediscover the city you call home. Explore hidden corners, hear untold stories, and experience the rich heritage that has shaped Singapore’s unique identity. From vibrant neighborhoods to iconic landmarks, this tour reveals the deeper layers of history often overlooked in our everyday lives.\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $59	CULTURE	BRAS BASAH BUGIS, 220 VICTORIA STREET, Singapore 188022	1.30068760710961	103.856241188732	2025-12-17 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/298994?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.606	2026-04-06 08:54:46.924	6	4	Rochor
656	DAY6 10th Anniversary Tour <The DECADE> in SINGAPORE	Korean pop-rock band DAY6 is set to celebrate their 10th anniversary with a special global anniversary tour, bringing a decade of music, passion, and unforgettable performances to fans worldwide — including Singapore in 2026.	CULTURE	Singapore Indoor Stadium	1.3028	103.8752	2026-04-18 00:00:00	2027-04-04 07:13:21.411	https://www.thekallang.com.sg/events/day6-10th-anniversary-tour-singapore	PUBLISHED	GOVERNMENT_API	2026-04-04 07:13:21.412	2026-04-06 12:02:06.218	6	7	Kallang
94	Wheel Throwing Pottery Experience	Get your hands messy in this 2 hour wheel throwing experience. Perfect for curious beginners, this session condenses the essence of 10 pottery lessons into one enriching workshop. You'll begin with a live demonstration on how to center, cone, and shape clay on the wheel. Guided by our instructor, you’ll create your first piece step-by-step. For your second piece, enjoy more creative freedom, explore, experiment, and express yourself with support as needed. This experience is designed to be calming, inspiring, and hands-on from start to finish.\nGenres: visualArts\nCategory: General\nLanguage: English\nPrice: From $94	CULTURE	GEYLANG CONSERVATION AREA, 475 GEYLANG ROAD, Singapore 389434	1.31355460451568	103.883331357983	2025-09-03 00:00:00	2026-04-30 00:00:00	https://www.sgculturepass.gov.sg/events/555273?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.393	2026-04-06 08:54:46.737	6	4	Paya Lebar
188	Symphony Beyond Time	A Night of Joy You Won’t Forget  Step into an unforgettable evening of music and meaning with Symphony Beyond Time, presented by Music for People (MFP). This landmark cultural initiative celebrates Beethoven’s enduring vision of harmony and brotherhood through two of his most iconic masterpieces:    - Triple Concerto in C major, Op. 56  - Symphony No. 9 in D minor, Op. 125    Leading the performance is the Elite Artists Trio, the only Steinway Artist Ensemble from Taiwan, bringing world-class artistry to Beethoven’s Triple Concerto. They are joined by Singapore’s distinguished soloists Jessica Chen, Anna Khoor, and William Lim, alongside guest tenor Jae Wook Lee from South Korea, under the baton of Audrey Chung, an inspiring and rising Asian conductor.    The evening culminates in the Ninth Symphony’s triumphant “Ode to Joy,” powered by the MFP Festival Choir, an awe-inspiring ensemble of over 180 voices, and the MFP Festival Orchestra, formed by seasoned Singapore musicians. Together,	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-06-03 00:00:00	2026-06-03 00:00:00	https://www.sgculturepass.gov.sg/events/time0626?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.539	2026-04-06 08:54:46.865	6	4	Singapore River
239	Restaurant Absurdities	Restaurant ABSURDITIES serves up a multi-room ‘fun-dining’ experience, where diners will travel from room to room throughout their meal, enjoying a 6-course gastronomical omakase menu along the way.\nGenres: theatre\nCategory: General\nLanguage: English\nPrice: From $221.29	CULTURE	Singapore	1.3521	103.8198	2025-09-20 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/116485?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.614	2026-04-06 08:54:46.928	6	4	Bishan
241	Make Your Own LED Neon Sign	All materials and tools will be provided. Finished neon signs belong to the customers.  The workshop is split into 3 sections.  First part will be laying the LED light strips onto the grooves of the acrylic signs.  Next, the participants will solder the connecting points between each of the LED strips.  Lastly, they will overlay the rubber tubes by cutting and bending them.  Accessibility Options: Touch/tactile experience\nGenres: visualArts\nCategory: General\nLanguage: English\nPrice: From $100	CULTURE	166 WOODLANDS STREET 13, Singapore 730166	1.43363334048141	103.775400477732	2025-09-13 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/NEONSIGN?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.617	2026-04-06 08:54:46.93	6	4	Woodlands
354	563110	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.487	2027-04-03 03:00:21.487	https://www.sgculturepass.gov.sg/events/563110?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.488	2026-04-05 12:29:37.357	6	4	Bishan
361	EXT2604 1a	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.52	2027-04-03 03:00:21.52	https://www.sgculturepass.gov.sg/events/EXT2604-1a?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.521	2026-04-05 12:29:37.359	6	4	Bishan
659	IVE WORLD TOUR <SHOW WHAT I AM> IN SINGAPORE	K-pop powerhouse IVE (ANYUJIN, GAEUL, REI, JANGWONYOUNG, LIZ, LEESEO ) has officially launched their second world tour, IVE WORLD TOUR <SHOW WHAT I AM>, signalling the beginning of an exciting new chapter in their global career	CULTURE	Singapore Indoor Stadium	1.3028	103.8752	2026-05-09 00:00:00	2027-04-04 07:13:21.425	https://www.thekallang.com.sg/events/ive-world-tour-singapore	PUBLISHED	GOVERNMENT_API	2026-04-04 07:13:21.425	2026-04-06 12:02:06.226	6	7	Kallang
826	Sunday Funfit Class	Pound Fitness is a unique workout program that combines drumming with high-intensity interval trainings.	CULTURE	269A, New Bridge Road, Singapore, 088747, Singapore	1.28246128643168	103.842295156634	2026-01-04 07:00:00	2026-12-27 08:00:00	https://www.eventbrite.com/e/sunday-funfit-class-tickets-1978378258628?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-05 01:46:01.188	2026-04-05 12:29:37.36	6	5	Outram
362	669055	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.522	2027-04-03 03:00:21.522	https://www.sgculturepass.gov.sg/events/669055?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.523	2026-04-05 12:29:37.363	6	4	Bishan
657	HWA Wheel, Walk or Jog (WWJ 2026)	Organised annually by HWA, WWJ 2026 is a social outreach event for the community on 18 April 2026 at OCBC Square. Come down and have fun at our game booths, and a scenic 2.6km WWJ route around the vicinity.	OTHER	OCBC Square	1.3028	103.8752	2026-04-18 00:00:00	2027-04-04 07:13:21.416	https://www.thekallang.com.sg/events/hwa-wheel-walk-or-jog-wwj-2026	PUBLISHED	GOVERNMENT_API	2026-04-04 07:13:21.417	2026-04-06 12:02:06.22	6	7	Kallang
357	SWF25T52	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.499	2027-04-03 03:00:21.499	https://www.sgculturepass.gov.sg/events/SWF25T52?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.5	2026-04-05 12:29:37.365	6	4	Bishan
363	SRIMAHA9	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.525	2027-04-03 03:00:21.525	https://www.sgculturepass.gov.sg/events/SRIMAHA9?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.526	2026-04-05 12:29:37.365	6	4	Bishan
364	QUWWA261	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.528	2027-04-03 03:00:21.528	https://www.sgculturepass.gov.sg/events/QUWWA261?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.528	2026-04-05 12:29:37.366	6	4	Bishan
365	276905	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.53	2027-04-03 03:00:21.53	https://www.sgculturepass.gov.sg/events/276905?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.53	2026-04-05 12:29:37.366	6	4	Bishan
370	12ANCECP	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.546	2027-04-03 03:00:21.546	https://www.sgculturepass.gov.sg/events/12ANCECP?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.547	2026-04-05 12:29:37.368	6	4	Bishan
367	Lite Bonsaitraditionsnov2025	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.538	2027-04-03 03:00:21.538	https://www.sgculturepass.gov.sg/events/lite_bonsaitraditionsnov2025?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.538	2026-04-05 12:29:37.36	6	4	Bishan
360	574288	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.516	2027-04-03 03:00:21.516	https://www.sgculturepass.gov.sg/events/574288?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.516	2026-04-05 12:29:37.368	6	4	Bishan
366	SOT2538 2	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.534	2027-04-03 03:00:21.534	https://www.sgculturepass.gov.sg/events/SOT2538-2?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.535	2026-04-05 12:29:37.369	6	4	Bishan
358	Strategic Strokes: Chinese Chess Calligraphy	Uncover the elegant connection between strategy and artistry at the Strategic Strokes workshop in Singapore. This immersive 1.5-hour experience bridges the worlds of Chinese chess (Xiangqi) and calligraphy, two of the most significant pillars of Chinese cultural heritage. Whether you are a history buff or a budding artist, you will find yourself captivated by the deep stories behind these ancient traditions.  During the session, you will explore the historical evolution of Xiangqi in Singapore before diving into the fluid beauty of Chinese calligraphy. You will get the chance to pick up a brush and practice writing traditional characters under expert guidance. By the end of the workshop, you will walk away with your very own handcrafted artwork and a newfound appreciation for these timeless arts.\nGenres: visualArts, family-friendly, senior-friendly, couple-friendly\nCategory: General\nLanguage: English, Mandarin\nPrice: From $100	CULTURE	SAINT VINCENT HOME, 261 WATERLOO STREET, Singapore 180261	1.29878752559509	103.851967011645	2026-01-04 00:00:00	2026-09-30 00:00:00	https://www.sgculturepass.gov.sg/events/p3rw9kowv?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-03 03:00:21.511	2026-04-06 08:54:46.981	6	4	Museum
658	2025-26 TREASURE TOUR [PULSE ON] IN SINGAPORE	Global K-pop sensation TREASURE is set to embark on their highly anticipated 2025-26 TREASURE TOUR [PULSE ON] IN SINGAPORE.	CULTURE	Singapore Indoor Stadium	1.3028	103.8752	2026-05-03 00:00:00	2027-04-04 07:13:21.42	https://www.thekallang.com.sg/events/2025-26-treasure-tour-pulse-singapore	PUBLISHED	GOVERNMENT_API	2026-04-04 07:13:21.421	2026-04-06 12:02:06.224	6	7	Kallang
368	Music1025	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.54	2027-04-03 03:00:21.54	https://www.sgculturepass.gov.sg/events/music1025?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.541	2026-04-05 12:29:37.361	6	4	Bishan
369	Sbc1125	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.543	2027-04-03 03:00:21.543	https://www.sgculturepass.gov.sg/events/sbc1125?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.543	2026-04-05 12:29:37.361	6	4	Bishan
825	Coding School for Kids Near Me: Lego Robotics Trial Classes (Ages 4 -12)	Lego Robotics Trial Classes – Beginner-friendly coding and robotics classes for kids aged 4 –12	CULTURE	151B Thomson Road, Singapore, Singapore 307606, Singapore	1.31812370721176	103.843898884933	2026-02-28 01:00:00	2026-12-19 02:00:00	https://www.eventbrite.sg/e/coding-school-for-kids-near-me-lego-robotics-trial-classes-ages-4-12-tickets-1983604183510?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-05 01:46:01.185	2026-04-05 12:29:37.358	6	5	Novena
827	A Guided Journey to Higher Inner States	37 Jalan Pemimpin\nVenue: MAPEXSingaporeMultiple dates\nPrice: Check ticket price on event	CULTURE	MAPEXSingaporeMultiple dates	1.3521	103.8198	2026-04-05 01:46:01.19	2027-04-05 01:46:01.19	https://www.eventbrite.com/e/a-guided-journey-to-higher-inner-states-tickets-1984100756774?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-05 01:46:01.19	2026-04-05 12:29:37.362	6	5	Bishan
95	Calligraphy Art Jam	Calligraphy Art Jam (Fully-Guided)  This fully-guided workshop by artist Sonia Ong gives a complete beginner’s introduction to Chinese calligraphy technique. Learn and practice the technique to calligraphic writing and what is acceptable or not by tradition. Create, improve or perfect your writing control and style with practice sheets. Contribute to a collaborative poem with fellow participants. Snack and free flow tea. 2 hours. $95  Pre-session dialogue, assignment and reference with Q and A time during 1 hour 30min practice session with snack and free flow tea $75\nGenres: heritage, visualArts, family-friendly, senior-friendly\nCategory: General\nLanguage: English, Mandarin\nPrice: From $75	CULTURE	CONCORDE SHOPPING CENTRE, 317 OUTRAM ROAD, Singapore 169075	1.28888605616528	103.834206802698	2025-09-01 00:00:00	2026-04-30 00:00:00	https://www.sgculturepass.gov.sg/events/pkl6r5lgj?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.394	2026-04-06 08:54:46.738	6	4	River Valley
379	SWF25T35	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.569	2027-04-03 03:00:21.569	https://www.sgculturepass.gov.sg/events/SWF25T35?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.569	2026-04-05 12:29:37.371	6	4	Bishan
380	Lite 7wondersofbigbigworld	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.571	2027-04-03 03:00:21.571	https://www.sgculturepass.gov.sg/events/lite_7wondersofbigbigworld?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.571	2026-04-05 12:29:37.372	6	4	Bishan
381	Has0925	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.574	2027-04-03 03:00:21.574	https://www.sgculturepass.gov.sg/events/has0925?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.575	2026-04-05 12:29:37.372	6	4	Bishan
374	2P26C1OP	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.556	2027-04-03 03:00:21.556	https://www.sgculturepass.gov.sg/events/2P26C1OP?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.557	2026-04-05 12:29:37.373	6	4	Bishan
372	SOFTARCH	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.551	2027-04-03 03:00:21.551	https://www.sgculturepass.gov.sg/events/SOFTARCH?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.551	2026-04-05 12:29:37.373	6	4	Bishan
662	G.E.M. I AM GLORIA World Tour 2.0 — Singapore	8 years later, “I AM GLORIA” World Tour 2.0 officially sets sail. G.E.M. spares no expense to deliver a breathtaking, cinematic concert experience—where music stirs the soul, embraces every weary heart, and reignites hope and courage within.	CULTURE	National Stadium	1.3028	103.8752	2026-05-23 00:00:00	2027-04-04 07:13:21.439	https://www.thekallang.com.sg/events/gem-i-am-gloria-world-tour-20-singapore	PUBLISHED	GOVERNMENT_API	2026-04-04 07:13:21.44	2026-04-06 12:02:06.231	6	7	Kallang
663	Ele Yan MOMENTⁿ 2026 World Tour - Singapore	Live Nation Singapore is proud to present the highly anticipated Ele Yan MOMENTⁿ 2026 World Tour - Singapore. This concert marks not only the first overseas stop of his 2026 world tour, but also Ele Yan’s debut performance in Singapore!	CULTURE	Singapore Indoor Stadium	1.3028	103.8752	2026-06-06 00:00:00	2027-04-04 07:13:21.443	https://www.thekallang.com.sg/events/ele-yan-momentn-2026-world-tour-singapore	PUBLISHED	GOVERNMENT_API	2026-04-04 07:13:21.443	2026-04-06 12:02:06.232	6	7	Kallang
664	Unlabelled Run 2026	Labels do not matter but people do. Negative labelling can limit one’s potential. Unlabelled Run (UR) aims to raise awareness about these labels and advocate the removal of prejudicial labels in our society.	SPORTS	Stadium Roar	1.3028	103.8752	2026-06-06 00:00:00	2027-04-04 07:13:21.446	https://www.thekallang.com.sg/events/unlabelled-run-2026	PUBLISHED	GOVERNMENT_API	2026-04-04 07:13:21.447	2026-04-06 12:02:06.234	6	7	Kallang
243	Art Jamming	Our Art Jamming Painting Session is a therapeutic, free-flow art experience designed for anyone to explore their creativity—no prior art experience needed. Whether you’re picking up a brush for the first time or you’re a seasoned painter, this session offers a relaxed and judgment-free space where self-expression is the main goal.\nGenres: visualArts, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $40	CULTURE	195 PEARL'S HILL TERRACE, Singapore 168976	1.28401889471841	103.841554531024	2025-09-04 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/ply4wico2?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.619	2026-04-06 08:54:46.932	6	4	Outram
660	Daniel Caesar - Son of Spergy Tour in Singapore	Daniel Caesar announces his headline 2026 tour in support of his album Son Of Spergy. Launching May 16th in Singapore, the Live Nation-promoted tour will see Daniel take his lauded discography across Asia and North America!	CULTURE	Singapore Indoor Stadium	1.3028	103.8752	2026-05-16 00:00:00	2027-04-04 07:13:21.431	https://www.thekallang.com.sg/events/daniel-caesar-son-spergy-tour-singapore	PUBLISHED	GOVERNMENT_API	2026-04-04 07:13:21.432	2026-04-06 12:02:06.228	6	7	Kallang
661	Laufey: A Matter of Time Tour in Singapore	A Grammy-winning singer-songwriter, Laufey is set to bring her highly anticipated Laufey: A Matter of Time Tour to Singapore, performing live on Tuesday, 19 May 2026 at Singapore Indoor Stadium.	CULTURE	Singapore Indoor Stadium	1.3028	103.8752	2026-05-19 00:00:00	2027-04-04 07:13:21.435	https://www.thekallang.com.sg/events/laufey-matter-time-tour-singapore	PUBLISHED	GOVERNMENT_API	2026-04-04 07:13:21.436	2026-04-06 12:02:06.229	6	7	Kallang
378	VN180125	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.567	2027-04-03 03:00:21.567	https://www.sgculturepass.gov.sg/events/VN180125?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.567	2026-04-05 12:29:37.369	6	4	Bishan
373	SWF25T24	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.553	2027-04-03 03:00:21.553	https://www.sgculturepass.gov.sg/events/SWF25T24?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.553	2026-04-05 12:29:37.374	6	4	Bishan
375	Pez948qul	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.558	2027-04-03 03:00:21.558	https://www.sgculturepass.gov.sg/events/pez948qul?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.559	2026-04-05 12:29:37.374	6	4	Bishan
376	1P26C1OP	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.56	2027-04-03 03:00:21.56	https://www.sgculturepass.gov.sg/events/1P26C1OP?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.561	2026-04-05 12:29:37.375	6	4	Bishan
377	TROUBADO	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.564	2027-04-03 03:00:21.564	https://www.sgculturepass.gov.sg/events/TROUBADO?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.565	2026-04-05 12:29:37.375	6	4	Bishan
667	Singapore Tennis Open 2026	Don’t miss a moment of the thrilling action as the world’s top female tennis stars battle it out in electrifying singles and doubles matches at this WTA500 event!!!	SPORTS	OCBC Arena	1.3028	103.8752	2026-09-21 00:00:00	2027-04-04 07:13:21.457	https://www.thekallang.com.sg/events/singapore-tennis-open-2026	PUBLISHED	GOVERNMENT_API	2026-04-04 07:13:21.458	2026-04-06 12:02:06.238	6	7	Kallang
668	Post Malone Presents The BIG ASS Stadium World Tour	9x diamond-certified global superstar Post Malone will return to Asia this September and October with Post Malone’s BIG ASS World Tour.	CULTURE	National Stadium	1.3028	103.8752	2026-09-25 00:00:00	2027-04-04 07:13:21.46	https://www.thekallang.com.sg/events/post-malone-presents-big-ass-stadium-world-tour	PUBLISHED	GOVERNMENT_API	2026-04-04 07:13:21.461	2026-04-06 12:02:06.239	6	7	Kallang
292	Pl48rqec2	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-01-30 16:00:00	2026-11-28 15:59:59	https://www.sgculturepass.gov.sg/events/pl48rqec2?lang=en	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.693	2026-04-05 12:29:37.378	6	4	Bishan
97	Aksara Bebas: Exploring Jawi through Calligraffiti	Name of event: Aksara Bebas: Exploring Jawi through Calligraffiti Date: Friday, 1 May 2026 Time: 3:00 - 4:30pm (approximately 90 mins) Venue: Gelam Room, Malay Heritage Centre Price: $25 per person (Culture Pass eligible)   Discover the expressive beauty of Jawi through this creative workshop where tradition meets contemporary street art. Participants will be introduced to the Jawi script and its cultural significance, which is vital to Malay literary heritage, before experimenting with modern, graffiti-inspired techniques.    Through guided practice, you’ll explore how heritage scripts can take on new artistic forms whilst staying rooted in their cultural meaning.    Join us for a bold and creative journey where heritage meets modern expression.\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $25	CULTURE	ISTANA KAMPONG GLAM, 85 SULTAN GATE, Singapore 198501	1.30238549657531	103.859901864649	2026-05-01 00:00:00	2026-05-01 00:00:00	https://www.sgculturepass.gov.sg/events/9401498599645?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.397	2026-04-06 08:54:46.741	6	4	Rochor
259	Personalised Perfume Making Workshop	Experience an immersive 2-hour Workshop Package designed to guide you through the art and science of perfume creation.\nGenres: heritage, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $100	CULTURE	SONG LIN BUILDING, 1 SYED ALWI ROAD, Singapore 207628	1.30634552691514	103.858739925463	2026-01-21 00:00:00	2026-07-17 00:00:00	https://www.sgculturepass.gov.sg/events/643470?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.643	2026-04-06 08:54:46.95	6	4	Rochor
272	Broderie Anglaise Workshop - Explore Scallop Stitches	Have you ever wondered how those delicate cut-outs in summer dresses or kebayas are made, or wished you could turn a tiny hole in your blouse into something beautiful instead of hiding it? Broderie Anglaise lets you do exactly that—transforming fabric with graceful, lacy openings and stitched details. In these Broderie Anglaise workshops, textile artist Agatha “Agy” Lee shares how this heritage technique continues to live on in her art practice. Drawing from her own artwork, she introduces Broderie Anglaise as both a functional and expressive stitch language.  In this Scallop Stitches workshop, learn how to transform your textile scraps into functional coasters with the Broderie Anglaise scallop stitch. These are the foundation stitches for creating beautiful patterns on fabric. Participants will be guided by textile artist, Agatha ‘Agy’, create their own hand-stitched coaster using remnant batik fabric from aNERD,  and take home a starter kit (needle, embroidery thread, fabric for 2 c	CULTURE	LITTLE INDIA CONSERVATION AREA, 29 PERAK ROAD, Singapore 208146	1.30463121379269	103.853449303785	2026-08-29 00:00:00	2026-08-29 00:00:00	https://www.sgculturepass.gov.sg/events/321414?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.662	2026-04-06 08:54:46.963	6	4	Rochor
665	2026 i-dle WORLD TOUR [Syncopation]	2026 i-dle WORLD TOUR [Syncopation] IN SINGAPORE” is organised by iMe Singapore and will be held at Singapore Indoor Stadium on 13 June 2026 (Saturday) at 5pm! Tickets are priced from $188 to $348.	CULTURE	Singapore Indoor Stadium	1.3028	103.8752	2026-06-13 00:00:00	2027-04-04 07:13:21.449	https://www.thekallang.com.sg/events/2026-i-dle-world-tour-syncopation	PUBLISHED	GOVERNMENT_API	2026-04-04 07:13:21.45	2026-04-06 12:02:06.235	6	7	Kallang
666	Xinyao 44th Reunion Concert	Join us for a nostalgic evening celebrating the timeless sounds of Xinyao.	CULTURE	Singapore Indoor Stadium	1.3028	103.8752	2026-07-03 00:00:00	2027-04-04 07:13:21.453	https://www.thekallang.com.sg/events/xinyao-44th-reunion-concert	PUBLISHED	GOVERNMENT_API	2026-04-04 07:13:21.453	2026-04-06 12:02:06.237	6	7	Kallang
855	Signature Floating Sound Bath in a Hammock	1 Teo Hong Road\nDate: Sun Apr 05 2026\nTime: 08:00 am\nVenue: 1 Teo Hong Rd, level 2SingaporeMultiple dates	CULTURE	1 Teo Hong Rd, level 2SingaporeMultiple dates	1.3521	103.8198	2026-04-05 00:00:00	2027-04-05 04:40:26.471	https://www.eventbrite.sg/e/signature-floating-sound-bath-in-a-hammock-tickets-1983152833510	CANCELLED	GOVERNMENT_API	2026-04-05 04:40:26.472	2026-04-05 12:29:37.381	6	5	Bishan
857	Signature Floating Sound Bath in a Hammock	1 Teo Hong Road\nVenue: 1 Teo Hong Rd, level 2SingaporeMultiple dates\nPrice: Check ticket price on event	CULTURE	1 Teo Hong Rd, level 2SingaporeMultiple dates	1.3521	103.8198	2026-04-05 04:40:26.552	2027-04-05 04:40:26.552	https://www.eventbrite.sg/e/signature-floating-sound-bath-in-a-hammock-tickets-1979908344155?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-05 04:40:26.553	2026-04-05 12:29:37.382	6	5	Bishan
382	LIFE2025	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.576	2027-04-03 03:00:21.576	https://www.sgculturepass.gov.sg/events/LIFE2025?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.577	2026-04-05 12:29:37.38	6	4	Bishan
103	Layar Tradisi: Build Your Own Mini Jong	Name of event: Layar Tradisi: Build Your Own Mini Jong Date: Sunday, 3 May 2026 Time: 10:30am - 12:30pm (approximately 2 hours) Venue: Gelam Room, Malay Heritage Centre Price: $50 per parent-child pair (Culture Pass eligible), suitable for children aged 5 and up   Dive into Singapore's rich maritime heritage through the art of building a traditional jong. This hands-on family workshop explores how these magnificent vessels once ruled the seas of Southeast Asia.    The jong was more than just a ship; it symbolised the seafaring skill, trading networks, and maritime strength that connected the Malay world to ports across the region and beyond.    Watch as Cik Fauzi, a traditional jong craftsman, demonstrates the intricate assembly of a traditional jong, sharing the skilled techniques passed down through generations. Then, families can work together to build their own miniature jong to create a meaningful keepsake. This workshop is perfect for families, bringing together learning, culture	CULTURE	ISTANA KAMPONG GLAM, 85 SULTAN GATE, Singapore 198501	1.30238549657531	103.859901864649	2026-05-03 00:00:00	2026-05-03 00:00:00	https://www.sgculturepass.gov.sg/events/9401508561117?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.406	2026-04-06 08:54:46.749	6	4	Rochor
856	Revitalising Morning Yoga	Greet the morning with yoga stretches and postures to awaken your body &amp; mind. Suitable for beginners and intermediate levels.	CULTURE	Canning Rise, Singapore, Singapore	1.29402175092115	103.848524873665	2024-11-02 00:00:00	2026-04-25 01:45:00	https://www.eventbrite.sg/e/revitalising-morning-yoga-tickets-1050319332397?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-05 04:40:26.546	2026-04-05 12:29:37.382	6	5	Museum
383	Cosmic1125	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.58	2027-04-03 03:00:21.58	https://www.sgculturepass.gov.sg/events/cosmic1125?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.58	2026-04-05 12:29:37.383	6	4	Bishan
385	Pbbucftml	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.585	2027-04-03 03:00:21.585	https://www.sgculturepass.gov.sg/events/pbbucftml?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.585	2026-04-05 12:29:37.383	6	4	Bishan
854	Revitalising Morning Yoga	Greet the morning with yoga stretches and postures to awaken your body & mind. Suitable for beginners and intermediate levels.	CULTURE	Fort Canning Green	1.3521	103.8198	2026-04-04 00:00:00	2027-04-05 04:40:26.451	https://www.eventbrite.sg/e/revitalising-morning-yoga-tickets-1985706577828	CANCELLED	GOVERNMENT_API	2026-04-05 04:40:26.452	2026-04-05 12:29:37.383	6	5	Bishan
386	570360	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.589	2027-04-03 03:00:21.589	https://www.sgculturepass.gov.sg/events/570360?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.59	2026-04-05 12:29:37.384	6	4	Bishan
669	LANY: soft world tour	Multi-platinum pop band LANY is set to return to Singapore as part of their highly anticipated “soft world tour,” with a one-night-only performance at the Singapore Indoor Stadium on 4 November 2026.	CULTURE	Singapore Indoor Stadium	1.3028	103.8752	2026-11-04 00:00:00	2027-04-04 07:13:21.463	https://www.thekallang.com.sg/events/lany-soft-world-tour	PUBLISHED	GOVERNMENT_API	2026-04-04 07:13:21.464	2026-04-06 12:02:06.242	6	7	Kallang
670	MY CHEMICAL ROMANCE LIVE IN SINGAPORE 2026	Iconic rock band My Chemical Romance will return to the Singapore Indoor Stadium on 10 & 11 November 2026 for their first regional show in over a decade, performing their hit songs “Welcome to the Black Parade,” “Helena,” and “I’m Not Okay (I Promise).”	CULTURE	Singapore Indoor Stadium	1.3028	103.8752	2026-11-10 00:00:00	2027-04-04 07:13:21.466	https://www.thekallang.com.sg/events/my-chemical-romance-live-singapore-2026	PUBLISHED	GOVERNMENT_API	2026-04-04 07:13:21.467	2026-04-06 12:02:06.244	6	7	Kallang
671	Guns N' Roses World Tour 2026	Guns N’ Roses is bringing their electrifying live show to Singapore for a one-night-only performance at the National Stadium on 25 November 2026.	CULTURE	National Stadium	1.3028	103.8752	2026-11-25 00:00:00	2027-04-04 07:13:21.469	https://www.thekallang.com.sg/events/guns-n-roses-world-tour-2026	PUBLISHED	GOVERNMENT_API	2026-04-04 07:13:21.47	2026-04-06 12:02:06.245	6	7	Kallang
538	Black Girl Book Fair!	We're a virtual book fair--for adults! Celebrating Black voices in fantasy fiction.	CULTURE	Online	1.3521	103.8198	2026-04-25 05:00:00	2026-04-26 04:30:00	https://www.eventbrite.com/e/black-girl-book-fair-tickets-1979838497241	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.431	2026-04-06 09:34:55.74	6	5	Bishan
106	Don't Call Us Poor: Lavender Heritage Tour	Step inside a world that is humble in size, yet rich in history and human spirit. This heritage trail uncovers a chapter of Singapore’s urban housing story that is often overlooked, where early public housing history still lives quietly in the present. In the pockets of Lavender and Jalan Besar, one room flats stand as reminders of the nation’s shift from crowded shophouse living to modern housing policies that shaped entire generations.  Learn why rental blocks were designed a certain way and understand the planning decisions behind them. Explore the unique layouts of these estates and see how shared spaces are used by the community. Along the way, the trail encourages you to consider what value and wealth meant to earlier residents, and how they remain rich in their own ways, through connection, resilience, and a deep sense of belonging.\nGenres: heritage, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $60	CULTURE	LAVENDER MRT STATION, 50 KALLANG ROAD, Singapore 208699	1.30739187893137	103.862784610013	2026-02-22 00:00:00	2026-05-04 00:00:00	https://www.sgculturepass.gov.sg/events/318002?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.411	2026-04-06 08:54:46.752	6	4	Rochor
399	TAMAI025	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.628	2027-04-03 03:00:21.628	https://www.sgculturepass.gov.sg/events/TAMAI025?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.628	2026-04-05 12:29:37.387	6	4	Bishan
276	Art jamming Workshop	Enjoy free-form and guided painting dates on canvas and tote bags at Hueplay Studio, a dedicated space for artistic escapes, sharing memories, and good times. Play with a vast selection of colours and tools, accompanied with good music, drinks, snacks, and friendly staff!  Accessibility options: Wheelchair accessible\nGenres: visualArts, family-friendly, senior-friendly, accessibility-friendly, couple-friendly\nCategory: General\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $38	CULTURE	ORCHARD CENTRAL, 181 ORCHARD ROAD, Singapore 238896	1.30083890839245	103.839434733899	2026-03-11 00:00:00	2026-08-31 00:00:00	https://www.sgculturepass.gov.sg/events/149958?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.668	2026-04-06 08:54:46.967	6	4	Orchard
277	Little India Heritage Walking Tour	Participants discover the history, trades, and multicultural spirit of Little India—through stories of buffalo pens, Indian migration, moneylenders, merchants, and vibrant festivities—while experiencing living heritage in the form of traditional trades, colourful architecture, and UNESCO-recognised hawker culture\nGenres: heritage, visualArts, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $30	CULTURE	LITTLE INDIA MRT STATION (NE7), 60 BUKIT TIMAH ROAD, Singapore 229900	1.30680019696174	103.849647059738	2025-09-24 00:00:00	2026-09-10 00:00:00	https://www.sgculturepass.gov.sg/events/plu5zwrw8?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.669	2026-04-06 08:54:46.969	6	4	Rochor
401	SWF25T56	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.633	2027-04-03 03:00:21.633	https://www.sgculturepass.gov.sg/events/SWF25T56?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.634	2026-04-05 12:29:37.389	6	4	Bishan
402	570933	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.635	2027-04-03 03:00:21.635	https://www.sgculturepass.gov.sg/events/570933?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.635	2026-04-05 12:29:37.39	6	4	Bishan
403	Lite Pinocchio0925	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.638	2027-04-03 03:00:21.638	https://www.sgculturepass.gov.sg/events/lite_pinocchio0925?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.639	2026-04-05 12:29:37.39	6	4	Bishan
400	Sgiff2025 At Home With Work	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.63	2027-04-03 03:00:21.63	https://www.sgculturepass.gov.sg/events/sgiff2025-at-home-with-work?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.63	2026-04-05 12:29:37.387	6	4	Bishan
404	Rave0326	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.64	2027-04-03 03:00:21.64	https://www.sgculturepass.gov.sg/events/rave0326?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.64	2026-04-05 12:29:37.391	6	4	Bishan
405	Lite Balloonsplatterart2025	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.642	2027-04-03 03:00:21.642	https://www.sgculturepass.gov.sg/events/lite_balloonsplatterart2025?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.643	2026-04-05 12:29:37.391	6	4	Bishan
406	Lite Mazutour2025	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.644	2027-04-03 03:00:21.644	https://www.sgculturepass.gov.sg/events/lite_mazutour2025?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.645	2026-04-05 12:29:37.392	6	4	Bishan
394	Lite Acrylicorchird01	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.614	2027-04-03 03:00:21.614	https://www.sgculturepass.gov.sg/events/lite_acrylicorchird01?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.615	2026-04-05 12:29:37.392	6	4	Bishan
387	Lite Ripplesoftime2025	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.592	2027-04-03 03:00:21.592	https://www.sgculturepass.gov.sg/events/lite_ripplesoftime2025?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.593	2026-04-05 12:29:37.393	6	4	Bishan
388	302322	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.595	2027-04-03 03:00:21.595	https://www.sgculturepass.gov.sg/events/302322?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.596	2026-04-05 12:29:37.393	6	4	Bishan
389	SOT2550 1a	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.597	2027-04-03 03:00:21.597	https://www.sgculturepass.gov.sg/events/SOT2550-1a?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.598	2026-04-05 12:29:37.394	6	4	Bishan
392	Piorv624u	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.61	2027-04-03 03:00:21.61	https://www.sgculturepass.gov.sg/events/piorv624u?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.61	2026-04-05 12:29:37.394	6	4	Bishan
393	271967	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.611	2027-04-03 03:00:21.611	https://www.sgculturepass.gov.sg/events/271967?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.612	2026-04-05 12:29:37.395	6	4	Bishan
395	574814	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.617	2027-04-03 03:00:21.617	https://www.sgculturepass.gov.sg/events/574814?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.618	2026-04-05 12:29:37.395	6	4	Bishan
397	585392	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.621	2027-04-03 03:00:21.621	https://www.sgculturepass.gov.sg/events/585392?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.622	2026-04-05 12:29:37.396	6	4	Bishan
390	Jazzjourney0326	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.599	2027-04-03 03:00:21.599	https://www.sgculturepass.gov.sg/events/jazzjourney0326?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.6	2026-04-05 12:29:37.396	6	4	Bishan
398	SOT2610 2	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.623	2027-04-03 03:00:21.623	https://www.sgculturepass.gov.sg/events/SOT2610-2?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.623	2026-04-05 12:29:37.397	6	4	Bishan
409	Grow1125	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.656	2027-04-03 03:00:21.656	https://www.sgculturepass.gov.sg/events/grow1125?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.656	2026-04-05 12:29:37.399	6	4	Bishan
293	An Actor’s Journey: Exploring Your Creative Toolkit	Curious about acting? Join us for a 1.5-hour acting workshop designed to ignite your passion and introduce you to the actor's toolkit. Through a variety of engaging exercises focusing on improvisation, character exploration, and storytelling, you'll gain a taste of the actor's craft in a fun and supportive setting. Whether you're a complete beginner or have some experience, this workshop offers a chance to explore your creative potential!\nPrice: 50\nLanguage: English\nKeywords: theatre	CULTURE	Singapore	1.3521	103.8198	2025-09-17 16:00:00	2026-12-10 15:59:59	https://www.sgculturepass.gov.sg/events/TPIACTOR	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.694	2026-04-05 12:29:37.399	6	4	Bishan
413	Sgiff2025 Sandbox	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.672	2027-04-03 03:00:21.672	https://www.sgculturepass.gov.sg/events/sgiff2025-sandbox?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.672	2026-04-05 12:29:37.4	6	4	Bishan
673	Pesta Raya – Malay Festival of Arts 2026	Imported from Esplanade What's On listings.	CULTURE	Esplanade, Singapore	1.2898	103.8553	2026-04-04 07:13:21.763	2027-04-04 07:13:21.763	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:21.764	2026-04-05 12:29:37.398	6	8	Singapore River
418	550244	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.683	2027-04-03 03:00:21.683	https://www.sgculturepass.gov.sg/events/550244?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.684	2026-04-05 12:29:37.4	6	4	Bishan
417	DIVORCEP	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.681	2027-04-03 03:00:21.681	https://www.sgculturepass.gov.sg/events/DIVORCEP?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.682	2026-04-05 12:29:37.403	6	4	Bishan
61	[title of show]	Directed by Eric Larrea and produced by Nathalie Ribette, this Singapore staging features an exciting cast of local talents — Andrew Marko, Daisy Anne, Rino Junior John, and Vanessa Kee — each bringing sharp comedic timing and heart to this four-person musical gem.  “[title of show]“ is a hilarious off-broadway, tony nominated musical about two writers writing a musical about two writers writing a musical!​  Jeff and Hunter, two struggling writers, hear about a new musical theatre festival. However, the deadline for submissions is a mere three weeks away. With nothing to lose, the pair decides to try to create something new with the help of their friends Susan, Heidi and Larry on the eighty- eights. With the cast in place, Jeff and Hunter begin a conversation about what to write about. ​    Eventually, Jeff suggests they write about what to write about. They make a pact to write up until the festival’s deadline and dream about the show changing their lives.​   [title of show] — taken f	CULTURE	1 SARKIES ROAD, Singapore 258130	1.31425501905539	103.836931082749	2026-04-15 00:00:00	2026-04-25 00:00:00	https://www.sgculturepass.gov.sg/events/title0426?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.346	2026-04-06 08:54:46.7	6	4	Newton
416	Jazzfireside0326	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.679	2027-04-03 03:00:21.679	https://www.sgculturepass.gov.sg/events/jazzfireside0326?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.679	2026-04-05 12:29:37.404	6	4	Bishan
674	A Tapestry of Sacred Music 2026	Imported from Esplanade What's On listings.	CULTURE	Esplanade, Singapore	1.2898	103.8553	2026-04-04 07:13:21.77	2027-04-04 07:13:21.77	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:21.77	2026-04-05 12:29:37.404	6	8	Singapore River
407	4P26C1OP	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.648	2027-04-03 03:00:21.648	https://www.sgculturepass.gov.sg/events/4P26C1OP?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.649	2026-04-05 12:29:37.405	6	4	Bishan
408	Lite Bookbinding02	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.65	2027-04-03 03:00:21.65	https://www.sgculturepass.gov.sg/events/lite_bookbinding02?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.651	2026-04-05 12:29:37.405	6	4	Bishan
410	Pzdnf90f8	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.659	2027-04-03 03:00:21.659	https://www.sgculturepass.gov.sg/events/pzdnf90f8?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.659	2026-04-05 12:29:37.406	6	4	Bishan
411	W4SRT025	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.663	2027-04-03 03:00:21.663	https://www.sgculturepass.gov.sg/events/W4SRT025?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.664	2026-04-05 12:29:37.406	6	4	Bishan
412	W6SRT025	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.667	2027-04-03 03:00:21.667	https://www.sgculturepass.gov.sg/events/W6SRT025?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.667	2026-04-05 12:29:37.407	6	4	Bishan
675	Flipside 2026	Imported from Esplanade What's On listings.	CULTURE	Esplanade, Singapore	1.2898	103.8553	2026-04-04 07:13:21.775	2027-04-04 07:13:21.775	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/flipside	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:21.776	2026-04-05 12:29:37.407	6	8	Singapore River
676	Mosaic Music Series	Imported from Esplanade What's On listings.	CULTURE	Esplanade, Singapore	1.2898	103.8553	2026-04-04 07:13:21.78	2027-04-04 07:13:21.78	https://www.esplanade.com/whats-on/festivals-and-series/series/mosaic-music-series	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:21.781	2026-04-05 12:29:37.408	6	8	Singapore River
677	Roald Dahl&#39;s The BFG	Imported from Esplanade What's On listings.	CULTURE	Esplanade, Singapore	1.2898	103.8553	2026-04-04 07:13:21.785	2027-04-04 07:13:21.785	https://www.esplanade.com/whats-on/2026/roald-dahls-the-bfg	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:21.785	2026-04-05 12:29:37.408	6	8	Singapore River
678	SG Culture Pass	Imported from Esplanade What's On listings.	CULTURE	Esplanade, Singapore	1.2898	103.8553	2026-04-04 07:13:21.791	2027-04-04 07:13:21.791	https://www.esplanade.com/whats-on/sg-culture-pass	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:21.791	2026-04-05 12:29:37.409	6	8	Singapore River
414	SOT2537 1a	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.675	2027-04-03 03:00:21.675	https://www.sgculturepass.gov.sg/events/SOT2537-1a?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.675	2026-04-05 12:29:37.401	6	4	Bishan
415	TDS25W02	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.677	2027-04-03 03:00:21.677	https://www.sgculturepass.gov.sg/events/TDS25W02?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.677	2026-04-05 12:29:37.403	6	4	Bishan
123	Hans Graf Farewell Series: Mystère de l’instant	From Dutilleux’s prismatic Mystère de l’instant to the vivacious finesse of Poulenc’s Sinfonietta, this programme encapsulates every facet of French musical art: alluring, thought-provoking, spontaneous. Hans Graf is joined by two young musical stars: violinist He Ziyu in two favourites of the virtuoso repertoire, Saint-Saëns’s rhapsodic Introduction and Rondo Capriccioso and Ravel’s fiery Tzigane; and Singaporean saxophonist Samuel Phua in Milhaud’s Scaramouche.  Accessibility Options: Wheelchair accessible\nGenres: music\nCategory: General\nLanguage: English\nPrice: From $15	CULTURE	VICTORIA CONCERT HALL, 11 EMPRESS PLACE, Singapore 179558	1.28833992689454	103.851652282501	2026-05-15 00:00:00	2026-05-15 00:00:00	https://www.sgculturepass.gov.sg/events/SOT2620-1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.44	2026-04-06 08:54:46.772	6	4	Singapore River
137	Danse de Rêve	Experience the elegance and artistry of Danses de Rêve, a spectacular collaboration between the Singapore Ballet and Alliance Française Singapour. Part of the prestigious vOilah! 2026 French festival, this performance celebrates French creativity through the universal language of dance. Set in the intimate Alliance Française Theatre, this showcase marks the festival debut for the Singapore Ballet, offering a rare opportunity to witness world-class choreography in a unique cultural setting.  The evening features an exquisite blend of new creations and beloved repertoire pieces, including a premiere by renowned French choreographer Claire Voss. Audiences will be treated to breathtaking excerpts from Choo San Goh’s Configurations and Janek Schergen’s Cinderella, alongside the return of Étienne Ferrère’s Singular. It is a curated journey through contemporary and classical ballet that promises to captivate seasoned enthusiasts and newcomers alike.  Accessibility options: Wheelchair accessib	CULTURE	1 SARKIES ROAD, Singapore 258130	1.31425501905539	103.836931082749	2026-05-16 00:00:00	2026-05-17 00:00:00	https://www.sgculturepass.gov.sg/events/p03p7h5pa?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.464	2026-04-06 08:54:46.787	6	4	Newton
679	Festivals &amp; Series	Imported from Esplanade What's On listings.	CULTURE	Esplanade, Singapore	1.2898	103.8553	2026-04-04 07:13:21.796	2027-04-04 07:13:21.796	https://www.esplanade.com/whats-on/festivals-and-series	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:21.797	2026-04-05 12:29:37.413	6	8	Singapore River
680	Festivals	Imported from Esplanade What's On listings.	CULTURE	Esplanade, Singapore	1.2898	103.8553	2026-04-04 07:13:21.803	2027-04-04 07:13:21.803	https://www.esplanade.com/whats-on/festivals-and-series/festivals	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:21.804	2026-04-05 12:29:37.413	6	8	Singapore River
681	Series	Imported from Esplanade What's On listings.	CULTURE	Esplanade, Singapore	1.2898	103.8553	2026-04-04 07:13:21.81	2027-04-04 07:13:21.81	https://www.esplanade.com/whats-on/festivals-and-series/series	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:21.811	2026-04-05 12:29:37.414	6	8	Singapore River
682	Free Programmes	Imported from Esplanade What's On listings.	CULTURE	Esplanade, Singapore	1.2898	103.8553	2026-04-04 07:13:21.816	2027-04-04 07:13:21.816	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:21.816	2026-04-05 12:29:37.414	6	8	Singapore River
289	Haunting Tales of Ubin	This is a 2.5 hour immersive walking tour that uses folklore and oral histories as a lens to explore the rich history and cultural landscape of Pulau Ubin.\nPrice: 89\nLanguage: English\nKeywords: heritage	CULTURE	Singapore	1.3521	103.8198	2025-10-23 16:00:00	2026-10-24 15:59:59	https://www.sgculturepass.gov.sg/events/586215	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.689	2026-04-05 12:29:37.41	6	4	Bishan
287	Singapore's Heritage Street of Temples	Explore the Singapore's version of our temple street lined with many Chinese Temples and get up close with several of these century old temples in Singapore! This must be the Singapore’s version of temple street. Get to know about how these temple built by different dialect group played their part by contributing to Singapore in the past (all the way back to 1800s) and present including gazetting one of the Public Holiday in Singapore!\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $40	CULTURE	FARRER PARK MRT STATION (NE8), 250 RACE COURSE ROAD, Singapore 218703	1.31190557325774	103.853477716509	2025-10-16 00:00:00	2026-09-30 00:00:00	https://www.sgculturepass.gov.sg/events/604433?lang=en	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.686	2026-04-06 07:36:42	6	4	Rochor
290	In The Mood For Love in Concert《花样年华》电影音乐会 [G]	Get ready to fall in love with In The Mood For Love in Concert, filmmaker Wong Kar Wai’s masterpiece brought to life in stunning full HD on the big screen, accompanied by a symphony orchestra performing the soundtrack live in perfect sync. Renowned for its poetic storytelling and lush visuals, In The Mood For Love is widely regarded as one of the most elegantly beautiful films ever made. With an emotionally rich score composed by Shigeru Umebayashi, this fully restored classic promises to be an immersive cinematic experience like no other.   First released in 2000, In The Mood For Love tells the tender, bittersweet story of a man (Tony Leung Chiu-wai) and a woman (Maggie Cheung) who discover their spouses are having an affair together. As they grapple with their own loneliness, they slowly form a deep connection that is both restrained and profoundly moving.   Premiering at the Cannes Film Festival, the film received universal acclaim, earning a nomination for the prestigious Palme d’O	CULTURE	Singapore	1.3521	103.8198	2026-10-23 16:00:00	2026-10-25 15:59:59	https://www.sgculturepass.gov.sg/events/moodforlove1026	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.69	2026-04-05 12:29:37.411	6	4	Bishan
683	Collaborations	Imported from Esplanade What's On listings.	CULTURE	Esplanade, Singapore	1.2898	103.8553	2026-04-04 07:13:21.823	2027-04-04 07:13:21.823	https://www.esplanade.com/whats-on/festivals-and-series/collaborations	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:21.824	2026-04-05 12:29:37.415	6	8	Singapore River
426	Lite Nksfestival25	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.71	2027-04-03 03:00:21.71	https://www.sgculturepass.gov.sg/events/lite_nksfestival25?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.71	2026-04-05 12:29:37.417	6	4	Bishan
144	Esplanade Presents Limelight 2026 Tanjong Katong Girls' School Symphonic Band	The Tanjong Katong Girls’ School Symphonic Band presents an evening of music that celebrates growth, resilience and the joy of making music together. Through a diverse selection of works, this concert showcases the dedication and musical journey of its student musicians.  The programme opens with the energetic Flight of the Thunderbird, showcasing the band’s vibrant and dynamic sound. As the evening unfolds, audiences will experience a variety of musical colours and styles, from familiar melodies to lively and expressive works that highlight the versatility of the band.  A special feature of the concert includes performances by student ensembles, highlighting the dedication and development of individual sections within the band. These moments allow young musicians to step forward and share their musical voices while contributing to the collective spirit of the ensemble.  The concert concludes with the heartfelt If We Hold On Together, a timeless reminder that perseverance, hope, and un	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-05-21 00:00:00	2026-05-21 00:00:00	https://www.sgculturepass.gov.sg/events/donatkgs0526?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.475	2026-04-06 08:54:46.797	6	4	Singapore River
296	Walk with Hantu: Changi	This is a 2.5-hour immersive walking tour that delves into the multi-layered history, folklore, and oral traditions of the Changi district. The programme uses supernatural stories as an educational medium to explore significant historical events and cultural beliefs unique to Singapore.\nPrice: 98\nLanguage: English\nKeywords: heritage	CULTURE	Singapore	1.3521	103.8198	2025-12-19 16:00:00	2026-12-26 15:59:59	https://www.sgculturepass.gov.sg/events/289258	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.699	2026-04-05 12:29:37.418	6	4	Bishan
420	Sgiff2025 A Useful Ghost	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.695	2027-04-03 03:00:21.695	https://www.sgculturepass.gov.sg/events/sgiff2025-a-useful-ghost?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.695	2026-04-05 12:29:37.419	6	4	Bishan
427	9223210860765	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.712	2027-04-03 03:00:21.712	https://www.sgculturepass.gov.sg/events/9223210860765?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.712	2026-04-05 12:29:37.415	6	4	Bishan
421	Rach0126	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.698	2027-04-03 03:00:21.698	https://www.sgculturepass.gov.sg/events/rach0126?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.699	2026-04-05 12:29:37.419	6	4	Bishan
423	291895	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.702	2027-04-03 03:00:21.702	https://www.sgculturepass.gov.sg/events/291895?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.703	2026-04-05 12:29:37.419	6	4	Bishan
424	Lite Sealcarving26	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.704	2027-04-03 03:00:21.704	https://www.sgculturepass.gov.sg/events/lite_sealcarving26?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.704	2026-04-05 12:29:37.42	6	4	Bishan
720	Tingkah Pandeka	Journey into Randai with artists who weave contemporary flair into the deep traditional roots of this performing art from Minangkabau.	CULTURE	Esplanade Courtyard	1.2898	103.8553	2026-04-16 18:40:00	2026-04-16 18:55:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/tingkah-pandeka	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.599	2026-04-06 12:02:15.516	6	8	Singapore River
722	Dendang Sayang - Irama Kasih dan Sayang	Be transported to the old days through a traditional poetic exchange of music reflecting love, longing and heartfelt connections.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-16 19:30:00	2026-04-16 20:00:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/dendang-sayang-irama-kasih-dan-sayang	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.611	2026-04-06 12:02:15.519	6	8	Singapore River
723	Randai Macbeth	Tragedy, deceit and despair: rediscover Shakespeare’s classic text through the lens of the Minangkabau art form, randai, blending storytelling, song and silat.	CULTURE	Esplanade Theatre Studio	1.2898	103.8553	2026-04-16 20:00:00	2026-04-16 21:50:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/randai-macbeth	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.62	2026-04-06 12:02:15.52	6	8	Singapore River
79	Sauce Discovery Tour	Admission to Nanyang Sauce Brewery +Private Guided Tour of Nanyang Sauce Brewery +1 set of 2 bottles of Mobile Nanyang Sauce Keychain retailing at $10​Start with a guide tour by our 3rd Generation Nanyang Sauce Family member who will bring you on a behind the scenes 1 hour private tour of Nanyang Sauce Brewery. From vintage terracotta vats to a private living museum, experience the sights, sounds and smell of the fermenting soy sauce as you go back in a time machine back to the way soy sauce was made hundreds of years ago and still being preserved at Nanyang Sauce Brewery. Hear the stories, see the archives, try the vintage equipment that goes into every step of the way of making soy sauce and marvel at the wisdom of our ancestors who may not have the technology of today but hand makes fermented soy sauce that is of such nutrition that not only does it nurture a healthy gut microbiome but is also rich withanti-aging bio-compounds\nGenres: heritage, family-friendly, senior-friendly\nCateg	CULTURE	18 CHIN BEE AVENUE, Singapore 619940	1.33323212657385	103.71110897496	2025-09-06 00:00:00	2026-06-28 00:00:00	https://www.sgculturepass.gov.sg/events/lite_saucediscoverytour01?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.372	2026-04-06 08:54:46.908	6	4	Boon Lay
721	Gotong Raya	Gotong Raya embodies togetherness, preserving and refreshing Malay music with vibrant arrangements, keeping tradition alive and relevant for today’s generation.	CULTURE	DBS Foundation Outdoor Theatre at Esplanade	1.2898	103.8553	2026-04-16 19:00:00	2026-04-16 19:45:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/gotong-raya	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.605	2026-04-06 12:02:15.518	6	8	Singapore River
298	168378	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2025-09-03 16:00:00	2026-12-30 15:59:59	https://www.sgculturepass.gov.sg/events/168378?lang=en	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.701	2026-04-05 12:29:37.416	6	4	Bishan
425	557540	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.708	2027-04-03 03:00:21.708	https://www.sgculturepass.gov.sg/events/557540?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.709	2026-04-05 12:29:37.416	6	4	Bishan
725	Pak Lebai Malang	Join The Storytelling Fairy on a journey into this classic Nusantara tale, filled with humour, music, and wisdom.	CULTURE	PIP's PLAYbox	1.2898	103.8553	2026-04-17 10:30:00	2026-04-17 11:00:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/pak-lebai-malang	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.634	2026-04-06 12:02:15.522	6	8	Singapore River
306	P3kznys5d	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2025-09-30 16:00:00	2026-12-31 15:59:59	https://www.sgculturepass.gov.sg/events/p3kznys5d?lang=en	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.713	2026-04-05 12:29:37.423	6	4	Bishan
726	Ritma & Pesona	Space Walk presents a percussion-driven set, blending samba-inspired rhythms with heartfelt Malay songwriting, jazzy finesse, and rich, textured grooves.	CULTURE	DBS Foundation Outdoor Theatre at Esplanade	1.2898	103.8553	2026-04-17 19:00:00	2026-04-17 19:45:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/ritma-and-pesona	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.641	2026-04-06 12:02:15.524	6	8	Singapore River
303	Singapore River Bumboat Cruise	Enjoy the rustic charm of the Singaporean bumboats - an iconic way to traverse the Singapore River for tourists and locals alike. Board the boat at Clarke Quay and enjoy a 40-minute cruise, passing by some of Singapore's popular riverside highlights. Sit outside or inside, and listen to the interesting commentary about all of these sights onboard.\nPrice: 28\nLanguage: English\nKeywords: heritage	CULTURE	Singapore	1.3521	103.8198	2025-12-16 16:00:00	2026-12-31 15:59:59	https://www.sgculturepass.gov.sg/events/632396	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.708	2026-04-05 12:29:37.424	6	4	Bishan
304	Under One Roof - Character-led Guided Tour Experience (Chinese)	Experience history like never before with our Under One Roof Characer-Led Tour Bundle!    Be led by a former resident who steps straight out of the past in 1950s, bringing the stories of Chinatown Heritage Centre to life through engaging storytelling and immersive performance.    Complete the experience with a soothing cup of herbal tea from AMACHA which are thoughtfully crafted from premium herbs, natural ingredients, and carefully sourced botanicals to ensure that every sip delivers both flavour and nourishment.    This curated experience includes the Under One Roof Character-Led Tour in Chinatown Heritage Centre, one medium beverage, and one slice of an Original Kueh Lapis from AMACHA.\nPrice: 35\nLanguage: Mandarin\nKeywords: heritage	CULTURE	Singapore	1.3521	103.8198	2025-11-19 16:00:00	2026-12-31 15:59:59	https://www.sgculturepass.gov.sg/events/292669	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.71	2026-04-05 12:29:37.425	6	4	Bishan
305	MONOPOLY : HIDDEN Singapore - Love, Lost & Found	Inspired by the classic board game and brought to life with HIDDEN’s signature storytelling, **MONOPOLY: HIDDEN Singapore** turns the city into an in-world adventure game. With the FIRST adventure in the series  **Love, Lost & Found**, explore Singapore’s hidden treasures as you embark on an adventure interwoven in a heartwarming love story.  The first 10 Coffee Meets Bagel couples to book this event will receive 10% discount off their ticket purchases. Find out more in the Coffee Meets Bagel app and their social media platforms.\nPrice: 36.9\nLanguage: English\nCategories: couple-friendly\nKeywords: heritage	CULTURE	Singapore	1.3521	103.8198	2025-11-04 16:00:00	2026-12-31 15:59:59	https://www.sgculturepass.gov.sg/events/607968	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.711	2026-04-05 12:29:37.425	6	4	Bishan
729	Dato‘ Zainalabidin – 50th Anniversary Concert	Legendary Malaysian artist Dato’ Zainalabidin returns to Singapore to commemorate more than five decades in the music industry!	CULTURE	Esplanade Concert Hall	1.2898	103.8553	2026-04-17 20:00:00	2026-04-17 21:30:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/dato-zainalabidin-50th-anniversary-concert	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.663	2026-04-06 12:02:15.527	6	8	Singapore River
730	The Crane “The Attic” Singapore Concert 2026	Mark your calendars: 鶴 The Crane is bringing the brand-new “The Attic” live performance to Singapore	CULTURE	Esplanade Annexe Studio	1.2898	103.8553	2026-04-17 20:00:00	2026-04-17 21:30:00	https://www.esplanade.com/whats-on/2026/the-crane-the-attic-singapore-concert-2026	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.671	2026-04-06 12:02:15.528	6	8	Singapore River
14	Esplanade Presents | Coffee Morning & Afternoon Tea Songs of the Goddess《女神的歌》 by Jessie Yeong 杨千荭	Songs of the Goddess features timeless pieces made famous by iconic female voices, such as Sally Yeh’s Whole Hearted, Jenny Tseng’s Cherry Pink & Apple Blossom Wine and Donna Chiu’s Beloved and My Love.  Accessibility options: Wheelchair accessible, Relaxed performance, Audio description\nGenres: music, senior-friendly, accessibility-friendly\nCategory: TBA\nLanguage: English\nAccessibility: Wheelchair accessible, Relaxed performance, Audio description\nPrice: From $21	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-04-06 00:00:00	2026-04-06 00:00:00	https://www.sgculturepass.gov.sg/events/cmat0426?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.278	2026-04-06 08:54:46.611	6	4	Singapore River
724	La Luna	Sharp, provocative and thought-provoking, La Luna is an unapologetic look at the tensions between tradition and change.	CULTURE	Singtel Waterfront Theatre at Esplanade	1.2898	103.8553	2026-04-16 20:00:00	2026-04-16 22:00:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/la-luna	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.626	2026-04-06 12:02:15.521	6	8	Singapore River
7	Donadss0426	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-03-31 16:00:00	2026-04-01 15:59:59	https://www.sgculturepass.gov.sg/events/donadss0426?lang=en	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.259	2026-04-05 12:29:37.422	6	4	Bishan
727	Rentak Raya	Join DMPA’s Nusantara Orchestra for a vibrant, interactive Raya celebration filled with Nusantara rhythms and heartfelt melodies that bring audiences together.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-17 19:30:00	2026-04-17 20:00:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/rentak-raya	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.649	2026-04-06 12:02:15.525	6	8	Singapore River
728	PUNO: Sewing Memories	Explore how life, death and memories are woven into the fabric of life in this moving production about single parent Puno and his daughter, Tala.	CULTURE	Esplanade Recital Studio	1.2898	103.8553	2026-04-17 20:00:00	2026-04-17 21:00:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/puno-sewing-memories	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.657	2026-04-06 12:02:15.526	6	8	Singapore River
428	ARTSG26V	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.713	2027-04-03 03:00:21.713	https://www.sgculturepass.gov.sg/events/ARTSG26V?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.714	2026-04-05 12:29:37.429	6	4	Bishan
429	Pavona1125	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.715	2027-04-03 03:00:21.715	https://www.sgculturepass.gov.sg/events/pavona1125?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.716	2026-04-05 12:29:37.43	6	4	Bishan
155	Industrial Relics & Wartime Secrets: Woodlands Factory Tour	Ever wanted to try urban exploration and uncover forgotten stories from Singapore’s early industrial years? This Woodlands factory tour takes you into the former Shell lubricant blending plant in Woodlands, where vintage machinery, production rooms, and old structures still stand as reminders of Singapore’s industrial growth.  As part of our Woodlands heritage tour, you will also see a former mental hospital and trace the footsteps of Vietnamese refugees who escaped the war at the grounds of the former Hawkins Road Refugee Camp, Singapore’s first and only refugee camp. As we venture further, we uncover a hidden World War II air raid shelter, accessible only by ladder, offering a rare glimpse into Singapore’s wartime landscape.\nGenres: heritage, family-friendly\nCategory: General\nLanguage: English\nPrice: From $100	CULTURE	215 MARSILING LANE, Singapore 730215	1.4476075755764	103.772062005139	2025-12-14 00:00:00	2026-05-23 00:00:00	https://www.sgculturepass.gov.sg/events/293992?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.491	2026-04-06 08:54:46.819	6	4	Woodlands
430	SWF25T01	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.718	2027-04-03 03:00:21.718	https://www.sgculturepass.gov.sg/events/SWF25T01?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.719	2026-04-05 12:29:37.431	6	4	Bishan
432	Amara0925	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.724	2027-04-03 03:00:21.724	https://www.sgculturepass.gov.sg/events/amara0925?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.724	2026-04-05 12:29:37.432	6	4	Bishan
433	Lite Bloomingtogether2	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.726	2027-04-03 03:00:21.726	https://www.sgculturepass.gov.sg/events/lite_bloomingtogether2?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.726	2026-04-05 12:29:37.433	6	4	Bishan
434	Lite Jomlaunchparty3	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.727	2027-04-03 03:00:21.727	https://www.sgculturepass.gov.sg/events/lite_jomlaunchparty3?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.728	2026-04-05 12:29:37.433	6	4	Bishan
116	Whispers of the Twin Quays	Whispers of the Twin Quays is a 90-minute guided heritage and urban planning experience by The Urbanist Singapore. This journey along the Singapore River explores how the area has been intentionally shaped, from the lively atmosphere of Clarke Quay to the layered, quieter character of Robertson Quay.  Along the way, uncover how policy, infrastructure, and adaptive reuse have defined the river’s identity. The experience concludes with an in-depth exploration of the historic Jiak Kim Street warehouses.  Tour Highlights    Upstream Shift – Observe the river’s transition from the vibrant energy of Clarke Quay to the calm of Robertson Quay.    The Lost Island – Discover the story of Pulau Saigon, once part of the river landscape.    Whispers of the Godowns – Step into the last three Jiak Kim Street warehouses, once central to trade, storage, and nightlife.   ️ Design in Plain Sight – Learn how thoughtful planning—from rooflines to promenades—shapes the river today. ✨ Heritage Reimagined – E	CULTURE	Singapore	1.3521	103.8198	2026-04-04 00:00:00	2026-05-09 00:00:00	https://www.sgculturepass.gov.sg/events/lite_whispersofthetwinquays1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.427	2026-04-06 08:54:46.764	6	4	Bishan
431	Hits1025	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.722	2027-04-03 03:00:21.722	https://www.sgculturepass.gov.sg/events/hits1025?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.722	2026-04-05 12:29:37.432	6	4	Bishan
435	Lite Utbt2025	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.729	2027-04-03 03:00:21.729	https://www.sgculturepass.gov.sg/events/lite_utbt2025?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.73	2026-04-05 12:29:37.433	6	4	Bishan
125	Cutting Through Culture: Chinese Paper Cutting	Discover the beauty of Chinese Paper Cutting (剪纸) in this 1.5 hours hands-on workshop that introduces a timeless folk art rich in symbolism and cultural meaning. Traditionally used to decorate windows, doors and festive spaces, paper cuttings often represent blessings such as good fortune, happiness, and longevity.  Participants will learn about the history of paper cutting and its role in Singapore’s Chinese communities, especially during celebrations like Chinese New Year and weddings. Guided step by step, they will practise folding, symmetrical cutting and motif creation to produce their own meaningful designs.  Brought to you by Trendsen Cultural Enterprise. Use your $100 SG Culture Pass credits for this workshop.  Note: The workshop will be conducted either at Arts Resource Hub @ 42 Waterloo Street or a classroom at Waterloo Centre. Both locations are located within 3 mins walk from Bras Basah MRT Station Exit E and 5 mins walk from Bencoolen MRT Station Exit B. Participants will 	CULTURE	42 WATERLOO STREET, Singapore 187951	1.29839675246549	103.850923236615	2026-02-13 00:00:00	2026-05-15 00:00:00	https://www.sgculturepass.gov.sg/events/634966?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.443	2026-04-06 08:54:46.774	6	4	Museum
184	Singapore National Monuments Walking Tour	Starting at the iconic Raffles Hotel, you’ll stroll through 12 must-see landmarks in a compact 2.5 to 3 km loop. Discover colonial-era gems like the Former City Hall, where WWII’s end was sealed, and immerse yourself in the serenity of historic temples, including Thian Hock Keng and Sri Mariamman Temple. Then, admire an eclectic mix of Gothic spires, neoclassical columns, and vibrant temple gopurams, reflecting Singapore’s multicultural history. This experience is perfect for history buffs, culture lovers, and photography enthusiasts, offering a deep dive into the city’s past. With a comfortable pace and plenty of opportunities to snap photos, this tour seamlessly blends history, culture, and architecture\nGenres: heritage, family-friendly\nCategory: General\nLanguage: English\nPrice: From $50	CULTURE	CITY HALL MRT STATION (EW13 / NS25), 150 NORTH BRIDGE ROAD, Singapore 179100	1.29293672227779	103.852585580366	2025-09-01 00:00:00	2026-05-31 00:00:00	https://www.sgculturepass.gov.sg/events/505842?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.534	2026-04-06 08:54:46.86	6	4	Museum
17	மறதி (Marathi – Forgetfulness), A Tamil Marabhu Musical Theatre Production	“மறதி (Marathi—Forgetfulness) is a 90-minute Tamil marabhu musical theatre production that explores the emotional, social, and cultural dimensions of memory loss through the lens of family relationships and community values.   The performance blends contemporary storytelling with unique Tamil folk art forms, live music, movement, and traditional performance aesthetics to create an immersive cultural experience for young audiences. The production aims to nurture empathy, intergenerational understanding, and appreciation of Tamil heritage among students. While addressing the theme of forgetfulness, the play ultimately focuses on what endures—identity, values, relationships, and cultural memory.   The programme is designed to be age-appropriate, educational, and emotionally engaging, making it suitable for both school audiences and the general public. For more details, visit www.aktheatre.com  Accessibility options: Wheelchair accessible\nGenres: heritage, theatre, music, dance, family-fri	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-04-10 00:00:00	2026-04-10 00:00:00	https://www.sgculturepass.gov.sg/events/lite_marathi2026akt?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.283	2026-04-06 08:54:46.629	6	4	Singapore River
442	SWF25T57	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.751	2027-04-03 03:00:21.751	https://www.sgculturepass.gov.sg/events/SWF25T57?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.751	2026-04-05 12:29:37.436	6	4	Bishan
443	Jazzkids0326	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.753	2027-04-03 03:00:21.753	https://www.sgculturepass.gov.sg/events/jazzkids0326?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.753	2026-04-05 12:29:37.434	6	4	Bishan
436	Cmat0126	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.734	2027-04-03 03:00:21.734	https://www.sgculturepass.gov.sg/events/cmat0126?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.735	2026-04-05 12:29:37.437	6	4	Bishan
449	Hainan1225	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.769	2027-04-03 03:00:21.769	https://www.sgculturepass.gov.sg/events/hainan1225?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.769	2026-04-05 12:29:37.435	6	4	Bishan
437	Snyco1225	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.736	2027-04-03 03:00:21.736	https://www.sgculturepass.gov.sg/events/snyco1225?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.737	2026-04-05 12:29:37.437	6	4	Bishan
439	P2yrl	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.743	2027-04-03 03:00:21.743	https://www.sgculturepass.gov.sg/events/p2yrl?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.744	2026-04-05 12:29:37.438	6	4	Bishan
444	Echoes1125	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.755	2027-04-03 03:00:21.755	https://www.sgculturepass.gov.sg/events/echoes1125?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.755	2026-04-05 12:29:37.439	6	4	Bishan
450	SOT2603 1	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.771	2027-04-03 03:00:21.771	https://www.sgculturepass.gov.sg/events/SOT2603-1?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.771	2026-04-05 12:29:37.435	6	4	Bishan
438	Mirror1225	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.741	2027-04-03 03:00:21.741	https://www.sgculturepass.gov.sg/events/mirror1225?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.742	2026-04-05 12:29:37.438	6	4	Bishan
445	P595vp2a2	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.756	2027-04-03 03:00:21.756	https://www.sgculturepass.gov.sg/events/p595vp2a2?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.757	2026-04-05 12:29:37.439	6	4	Bishan
446	Opera1025	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.761	2027-04-03 03:00:21.761	https://www.sgculturepass.gov.sg/events/opera1025?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.761	2026-04-05 12:29:37.439	6	4	Bishan
447	SWF25T58	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.763	2027-04-03 03:00:21.763	https://www.sgculturepass.gov.sg/events/SWF25T58?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.763	2026-04-05 12:29:37.44	6	4	Bishan
448	Namhwa0326	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.766	2027-04-03 03:00:21.766	https://www.sgculturepass.gov.sg/events/namhwa0326?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.766	2026-04-05 12:29:37.44	6	4	Bishan
440	Hhc0925	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.746	2027-04-03 03:00:21.746	https://www.sgculturepass.gov.sg/events/hhc0925?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.747	2026-04-05 12:29:37.441	6	4	Bishan
441	Pthaf	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.749	2027-04-03 03:00:21.749	https://www.sgculturepass.gov.sg/events/pthaf?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.75	2026-04-05 12:29:37.441	6	4	Bishan
455	276904	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.779	2027-04-03 03:00:21.779	https://www.sgculturepass.gov.sg/events/276904?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.78	2026-04-05 12:29:37.443	6	4	Bishan
456	9273245434077	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.785	2027-04-03 03:00:21.785	https://www.sgculturepass.gov.sg/events/9273245434077?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.786	2026-04-05 12:29:37.443	6	4	Bishan
74	DJ Workshop	This DJ Workshop is a single-session, hands-on introduction to the art of DJing, led by DJ Tinc, a seasoned and internationally experienced Singapore-based DJ. Participants will be introduced to DJ equipment, basic mixing concepts, and performance techniques through a live demonstration, followed by guided practice. Each participant will have the opportunity to try mixing on DJ consoles, learning how DJs shape rhythm, transitions, and energy in a set.   The session is beginner-friendly and designed to encourage public participation in music and DJ culture. This event is Culture Pass Credit eligible, and limited to only 8 participants.  Accessibility Options: Wheelchair accessible\nGenres: music, family-friendly, senior-friendly, accessibility-friendly\nCategory: TBA\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $100	CULTURE	OXLEY BIZHUB, 67 UBI ROAD 1, Singapore 408730	1.3321676565783	103.890843131464	2026-01-28 00:00:00	2026-05-31 00:00:00	https://www.sgculturepass.gov.sg/events/lite_djworkshop28jan?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.364	2026-04-06 08:54:46.854	6	4	Geylang
457	Journey1025	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.787	2027-04-03 03:00:21.787	https://www.sgculturepass.gov.sg/events/journey1025?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.787	2026-04-05 12:29:37.445	6	4	Bishan
458	592095	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.789	2027-04-03 03:00:21.789	https://www.sgculturepass.gov.sg/events/592095?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.789	2026-04-05 12:29:37.445	6	4	Bishan
797	The Art of Chant: Quranic Recitation	Where breath becomes prayer and the Quran lives not in ink but in sound—a journey of faith, emotion, and divine artistry.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-05-03 17:30:00	2026-05-03 18:15:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/the-art-of-chant-quranic-recitation	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.153	2026-04-06 12:02:15.594	6	8	Singapore River
459	544057	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.79	2027-04-03 03:00:21.79	https://www.sgculturepass.gov.sg/events/544057?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.791	2026-04-05 12:29:37.446	6	4	Bishan
462	Lite Kuehandpuff1	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.797	2027-04-03 03:00:21.797	https://www.sgculturepass.gov.sg/events/lite_kuehandpuff1?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.797	2026-04-05 12:29:37.447	6	4	Bishan
731	Margasatwa	Experience Margasatwa’s signature fusion rock as 1970s Nusantara psychedelia, jazz, Malay folk and ballads collide.	CULTURE	DBS Foundation Outdoor Theatre at Esplanade	1.2898	103.8553	2026-04-17 20:15:00	2026-04-17 21:00:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/margasatwa	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.679	2026-04-06 12:02:15.529	6	8	Singapore River
463	Lite Watercolourpaintingfeb26	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.798	2027-04-03 03:00:21.798	https://www.sgculturepass.gov.sg/events/lite_watercolourpaintingfeb26?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.799	2026-04-05 12:29:37.447	6	4	Bishan
451	Ymcc0925	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.772	2027-04-03 03:00:21.772	https://www.sgculturepass.gov.sg/events/ymcc0925?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.773	2026-04-05 12:29:37.448	6	4	Bishan
453	572649	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.776	2027-04-03 03:00:21.776	https://www.sgculturepass.gov.sg/events/572649?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.776	2026-04-05 12:29:37.448	6	4	Bishan
454	Lite Peranakanshophousepaintingnov25	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.778	2027-04-03 03:00:21.778	https://www.sgculturepass.gov.sg/events/lite_peranakanshophousepaintingnov25?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.778	2026-04-05 12:29:37.448	6	4	Bishan
460	SWF25FP1	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.792	2027-04-03 03:00:21.792	https://www.sgculturepass.gov.sg/events/SWF25FP1?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.792	2026-04-05 12:29:37.446	6	4	Bishan
198	Brewing Heritage: A Journey into Chinese Tea Art	Discover the art of Chinese tea in Brewing Heritage: A Journey into Chinese Tea Art, a 1.5-hour hands-on workshop. Explore the origins of tea, its role in Singaporean traditions, and the values of mindfulness and harmony it represents. Learn to identify different tea types, their flavours, benefits, and cultural symbolism  Guided by an authentic tea set — including the gaiwan, fairness cup, aroma cups, and tea tongs — you’ll practise traditional brewing techniques and etiquette. Prepare and serve tea, savour its aromas, and reflect on its meaning. Ideal for families, friends, or curious learners, this workshop offers a mindful and memorable way to experience living heritage.  Note: The workshop will be conducted either at Arts Resource Hub @ 42 Waterloo Street or a classroom at Waterloo Centre. Both locations are located within 3 mins walk from Bras Basah MRT Station Exit E and 5 mins walk from Bencoolen MRT Station Exit B. Participants will receive an email with the exact location at 	CULTURE	42 WATERLOO STREET, Singapore 187951	1.29839675246549	103.850923236615	2026-01-09 00:00:00	2026-06-12 00:00:00	https://www.sgculturepass.gov.sg/events/593202?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.554	2026-04-06 08:54:46.878	6	4	Museum
732	Introduction to Randai: Movement, Music and Storytelling	Join this introductory workshop to experience and explore the cultural roots of randai, a Minangkabau tradition.	CULTURE	Esplanade Rehearsal Studio (Meeting Point: Theatre Studio, Level 4, 15mins before start time)	1.2898	103.8553	2026-04-18 11:00:00	2026-04-18 12:30:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/introduction-to-randai-movement-music-and-storytelling	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.686	2026-04-06 12:02:15.531	6	8	Singapore River
474	570340	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.827	2027-04-03 03:00:21.827	https://www.sgculturepass.gov.sg/events/570340?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.827	2026-04-05 12:29:37.452	6	4	Bishan
475	Pfzkbxfza	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.829	2027-04-03 03:00:21.829	https://www.sgculturepass.gov.sg/events/pfzkbxfza?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.829	2026-04-05 12:29:37.452	6	4	Bishan
476	CLUETSCS	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.832	2027-04-03 03:00:21.832	https://www.sgculturepass.gov.sg/events/CLUETSCS?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.832	2026-04-05 12:29:37.453	6	4	Bishan
477	Moon1025	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.833	2027-04-03 03:00:21.833	https://www.sgculturepass.gov.sg/events/moon1025?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.834	2026-04-05 12:29:37.453	6	4	Bishan
469	573690	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.813	2027-04-03 03:00:21.813	https://www.sgculturepass.gov.sg/events/573690?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.813	2026-04-05 12:29:37.45	6	4	Bishan
481	Odyssey1125	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.841	2027-04-03 03:00:21.841	https://www.sgculturepass.gov.sg/events/odyssey1125?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.841	2026-04-05 12:29:37.456	6	4	Bishan
482	Lite Majulahsingapurawiththeurbanistsingapore2	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.843	2027-04-03 03:00:21.843	https://www.sgculturepass.gov.sg/events/lite_majulahsingapurawiththeurbanistsingapore2?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.843	2026-04-05 12:29:37.456	6	4	Bishan
391	A Wedding of Traditions: The Chulia Experience	A Wedding of Traditions: The Chulia Experience is a curated cultural showcase by Shaabaz Kitchen that celebrates the vibrant heritage of the Chulia community in Singapore. Presented as a unique concept, “a wedding without a couple,” the event allows participants to experience the atmosphere of a traditional Chulia wedding without the formalities of an actual marriage.  Accessibility options: Wheelchair accessible\nGenres: heritage, family-friendly, senior-friendly, accessibility-friendly, couple-friendly\nCategory: General\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $50	CULTURE	FUQING BUILDING, 2 ALLENBY ROAD, Singapore 209973	1.31073366638406	103.859351287829	2026-04-12 00:00:00	2026-04-12 00:00:00	https://www.sgculturepass.gov.sg/events/UVK786CE?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-03 03:00:21.605	2026-04-06 08:54:46.638	6	4	Rochor
465	Lite Jrawingwithjagua1	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.806	2027-04-03 03:00:21.806	https://www.sgculturepass.gov.sg/events/lite_jrawingwithjagua1?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.806	2026-04-05 12:29:37.457	6	4	Bishan
466	SWF25T25	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.807	2027-04-03 03:00:21.807	https://www.sgculturepass.gov.sg/events/SWF25T25?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.808	2026-04-05 12:29:37.457	6	4	Bishan
467	Pa4zebbxq	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.809	2027-04-03 03:00:21.809	https://www.sgculturepass.gov.sg/events/pa4zebbxq?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.81	2026-04-05 12:29:37.458	6	4	Bishan
471	Lite Hawparvillaphotowalk1	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.82	2027-04-03 03:00:21.82	https://www.sgculturepass.gov.sg/events/lite_hawparvillaphotowalk1?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.821	2026-04-05 12:29:37.458	6	4	Bishan
472	Lite 20251101chinesecomicdoodlingworkshop	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.823	2027-04-03 03:00:21.823	https://www.sgculturepass.gov.sg/events/lite_20251101chinesecomicdoodlingworkshop?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.824	2026-04-05 12:29:37.459	6	4	Bishan
468	Cinderella1225	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.811	2027-04-03 03:00:21.811	https://www.sgculturepass.gov.sg/events/cinderella1225?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.811	2026-04-05 12:29:37.459	6	4	Bishan
470	SB2025P1	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.814	2027-04-03 03:00:21.814	https://www.sgculturepass.gov.sg/events/SB2025P1?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.815	2026-04-05 12:29:37.45	6	4	Bishan
186	Experience SG Heritage: Make Your Own Samfu or Kebaya	Explore Singapore’s living heritage through the story of the samfu top, an everyday garment reimagined for modern life, in this half-day workshop. In a calm, beginner-friendly session with step-by-step guidance, participants will create a stylish, versatile top to take home, along with a meaningful keepsake.\nGenres: heritage, family-friendly, senior-friendly, couple-friendly\nCategory: General\nLanguage: English\nPrice: From $200	CULTURE	BINJAI PARK, 7A BINJAI PARK, Singapore 589821	1.33586387325299	103.786665379007	2026-03-04 00:00:00	2026-06-01 00:00:00	https://www.sgculturepass.gov.sg/events/650823?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.536	2026-04-06 08:54:46.863	6	4	Bukit Timah
473	289330	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.825	2027-04-03 03:00:21.825	https://www.sgculturepass.gov.sg/events/289330?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.826	2026-04-05 12:29:37.451	6	4	Bishan
478	Teochew1125	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.835	2027-04-03 03:00:21.835	https://www.sgculturepass.gov.sg/events/teochew1125?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.836	2026-04-05 12:29:37.454	6	4	Bishan
479	Py64mgj3q	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.837	2027-04-03 03:00:21.837	https://www.sgculturepass.gov.sg/events/py64mgj3q?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.838	2026-04-05 12:29:37.455	6	4	Bishan
480	9160907784413	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.839	2027-04-03 03:00:21.839	https://www.sgculturepass.gov.sg/events/9160907784413?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.84	2026-04-05 12:29:37.455	6	4	Bishan
23	Singapore Food Clay Trinket Tray Workshop by Hands On Klay	Celebrate Singapore’s local food culture through hands-on craft in our Singapore Heritage Food Clay Trinket Tray Workshop by Hands On Klay. This is a beginner-friendly session, suitable for all ages and gender participants will handbuild their own trinket tray or coaster using air-dry clay, then sculpt and paint their beloved local foods such as Chicken rice, chilli crab, Laksa etc.  Through this creative and tactile experience, participants will explore Singapore’s diverse culinary heritage while expressing their personal creativity. Each participant will complete a functional art piece, perfect as a display or useful trinket tray for accessories, keys, or coaster for cups.  Accessibility Options: Wheelchair accessible\nGenres: visualArts, family-friendly, senior-friendly, accessibility-friendly\nCategory: General\nLanguage: English, Mandarin\nAccessibility: Wheelchair accessible\nPrice: From $100	CULTURE	JEN SINGAPORE ORCHARDGATEWAY BY SHANGRI-LA, 277 ORCHARD ROAD, Singapore 238858	1.30048912114759	103.839325098352	2026-01-26 00:00:00	2026-04-12 00:00:00	https://www.sgculturepass.gov.sg/events/pzrq939a4?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.291	2026-04-06 08:54:46.641	6	4	Orchard
26	Glass Painting: Transforming Clear Surfaces into Colourful Stories	Step into a world of colour, light, and creativity in this family-friendly glass painting workshop designed for adults, teens, and children aged 7 and up. No prior experience needed!\nGenres: heritage, visualArts, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $80	CULTURE	42 WATERLOO STREET, Singapore 187951	1.29839675246549	103.850923236615	2025-09-21 00:00:00	2026-04-12 00:00:00	https://www.sgculturepass.gov.sg/events/p8ps3yzuy?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.296	2026-04-06 08:54:46.646	6	4	Museum
834	Prevent in Education - Early Years Foundation Stage Training	Learn how to prevent issues and support children's development in the Early Years Foundation Stage through our online training session!	CULTURE	Online	1.3521	103.8198	2026-04-29 15:00:00	2026-04-29 16:15:00	https://www.eventbrite.co.uk/e/prevent-in-education-early-years-foundation-stage-training-tickets-1535605771199	CANCELLED	GOVERNMENT_API	2026-04-05 02:46:57.765	2026-04-06 07:36:42.569	6	5	Bishan
260	Dragon Kiln Excursion and Pottery Workshop Experience	Discover how Thow Kwang Pottery Jungle keeps the flames of the Dragon Kiln still burning till date and get busy with hands by hand-building your very own item. The product will be then fired by our team and ready for collection in no time. Find out more at https://www.potteryjungle.com/sg-culture-pass  Accessibility Options: Wheelchair accessible\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $74	CULTURE	THOW KWANG POTTERY JUNGLE, 85 LORONG TAWAS, Singapore 639823	1.3535023145615	103.69289537743	2025-11-08 00:00:00	2026-07-18 00:00:00	https://www.sgculturepass.gov.sg/events/lite_dragonkilnpottery1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.644	2026-04-06 08:54:46.952	6	4	Boon Lay
175	Lush Life by Ong Keng Sen / T:>Works, Jacintha, Dick Lee	Two of Singapore's most iconic and contrasting voices share one stage in a groundbreaking new work.  Helmed by internationally acclaimed Singapore director Ong Keng Sen known for his distinct aesthetic in creating documentary performance through collaboration with his performers and extensive research, Lush Life is an intimate documentary piece that weaves the lives, artistry and connections between the sublime, audiophile-grade jazz of songbird Jacintha and the bohemian spirit of pop icon Dick Lee.  Through personal narratives, archival traces and live music, this distilled work paints a dual portrait of artistic and life pursuits. Sink into the lush world of Jacintha's music and Lee's vibrant classics, revealed as chapters in their lives. Lush Life is a conversation across styles and generations, a meditation on what it means to live a creative life in its most resonant form.  This programme is part of the Singapore International Festival of Arts (SIFA) 2026, organised by Arts House 	CULTURE	VICTORIA THEATRE, 9 EMPRESS PLACE, Singapore 179556	1.28837880986783	103.85164931096	2026-05-29 00:00:00	2026-05-30 00:00:00	https://www.sgculturepass.gov.sg/events/SIFA2607?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.52	2026-04-06 08:54:46.844	6	4	Singapore River
25	The Swing Era - Introduction to the 1930s & 40s through its Dance, Music & Culture	The 1930s & 40s are fondly remembered as the era of the Hollywood Musical Movie and also as the era of the big bands, but it is so much more. Revisit history in this 1h workshop as we look back on the events after the Great Depression of the early 30s and how it shaped the lives of Americans and why everyone was dancing. Learn iconic swing dance moves and steps and dance to the music of the famous big band orchestras - Count Basie, Benny Goodman and more! We trace the evolution of the dance, music & lifestyles through through the 30s and 40s till its fading away in the 50s, giving way to rock & roll, bebop and rhythm & blues.\nGenres: dance, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $25	CULTURE	MIDLAND HOUSE, 112 MIDDLE ROAD, Singapore 188970	1.29907498369995	103.853742833504	2025-09-28 00:00:00	2026-04-12 00:00:00	https://www.sgculturepass.gov.sg/events/pwozk3f9y?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.294	2026-04-06 08:54:46.644	6	4	Rochor
160	[AFCC 2026 Public Programme] Open a Book with Sound and Touch	In this workshop based broadly on a local children's picture book inspired by a true story written by Lee Seow Ser entitled My Name is Ling. I am Blind., the audience, both young and young-at-heart, will be guided and invited to experience sensorial and human-centric story elements to deepen their understanding of another's world－where Ling grows up without sight yet lives a life full of resilience and purpose, and with needs and dreams not so different from those of others.  Accessibility options: Wheelchair accessible\nGenres: literaryArts, family-friendly, accessibility-friendly\nCategory: General\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $15	CULTURE	CENTRAL PUBLIC LIBRARY, 100 VICTORIA STREET, Singapore 188064	1.29743229408405	103.854071363949	2026-05-24 00:00:00	2026-05-24 00:00:00	https://www.sgculturepass.gov.sg/events/AF26PPW3?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.499	2026-04-06 08:54:46.826	6	4	Museum
168	Orchid Floral Resin Coaster Workshop	Whether you are a crafting enthusiast or a curious beginner, this workshop offers a creative way to make personalised, functional art pieces for your home. Join us for a fun and immersive experience, and leave with beautifully crafted coasters and new skills to explore!  All participants will bring home:  * 1 Floral Resin Art Coaster (1 week later)  Points to note:  * Our resin takes 2-3 days to harden so you will need to leave it to dry. * We help you do a 2nd layer to seal the coaster * Can be self-collected at Orchard Gateway Retail Store or opt for courier to one location at $5.  Accessibility Options: Wheelchair accessible\nGenres: visualArts, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $78	CULTURE	JEN SINGAPORE ORCHARDGATEWAY BY SHANGRI-LA, 277 ORCHARD ROAD, Singapore 238858	1.30048912114759	103.839325098352	2025-09-01 00:00:00	2026-05-27 00:00:00	https://www.sgculturepass.gov.sg/events/550155?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.51	2026-04-06 08:54:46.835	6	4	Orchard
169	Clay & Culture: Exploring the Art of Clay Sculpture	Discover the traditional Chinese folk art of Clay Sculpture in this 1.5 hours hands-on workshop. Once a familiar sight in traditional markets and temple fairs, clay sculpture transformed simple dough into expressive figures, animals and symbolic motifs that conveyed stories, blessings, and festive joy.  Brought to Singapore by early Chinese immigrants, this craft became part of local celebrations and community life. Participants will learn about its cultural significance and heritage roots while shaping their own clay creations, reimagining this nostalgic art form for modern audiences of all ages.  Brought to you by Trendsen Cultural Enterprise. Use your $100 SG Culture Pass credits for this workshop.  Note: The workshop will be conducted either at Arts Resource Hub @ 42 Waterloo Street or a classroom at Waterloo Centre. Both locations are located within 3 mins walk from Bras Basah MRT Station Exit E and 5 mins walk from Bencoolen MRT Station Exit B. Participants will receive an email 	CULTURE	42 WATERLOO STREET, Singapore 187951	1.29839675246549	103.850923236615	2026-02-27 00:00:00	2026-05-28 00:00:00	https://www.sgculturepass.gov.sg/events/633392?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.512	2026-04-06 08:54:46.836	6	4	Museum
152	Art of Caricature with Cartoon.SG	Discover the hilarious and engaging art of caricature drawing with Kamal Dollah, founder of www.cartoon.sg and Kamal Arts (www.kamal.sg). This two-hour programme introduces the artform and systematically guides you through the essential techniques and observational skills needed to capture personality and likeness with a playful, exaggerated twist. Whether you're a budding artist or hobbyist, acquire a fun new skill, with the perfect opportunity to learn from a master. The ability to draw caricatures by raw observation and by hand is still a rare and remarkable skill that embodies personal perception, wit, and spontaneity — qualities that no AI algorithm can fully replicate. It reflects not just technical prowess but a deep understanding of human expression, allowing for a level of satire, exaggeration, and charm that resonates uniquely with viewers.\nGenres: visualArts\nCategory: TBA\nLanguage: English\nPrice: From $46	CULTURE	PPIS FAMILY SERVICE CENTRE (EAST), 1 ENGKU AMAN TURN, Singapore 408528	1.31652817716769	103.896555021986	2026-04-11 00:00:00	2026-05-23 00:00:00	https://www.sgculturepass.gov.sg/events/lite_caricature2026apr?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.487	2026-04-06 08:54:46.814	6	4	Paya Lebar
493	9211267776733	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.866	2027-04-03 03:00:21.866	https://www.sgculturepass.gov.sg/events/9211267776733?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.866	2026-04-05 12:29:37.466	6	4	Bishan
494	Lite Vaclifeinanaiera15a	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.868	2027-04-03 03:00:21.868	https://www.sgculturepass.gov.sg/events/lite_vaclifeinanaiera15a?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.868	2026-04-05 12:29:37.467	6	4	Bishan
495	Lite Armenianstsketchwalk11	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.869	2027-04-03 03:00:21.869	https://www.sgculturepass.gov.sg/events/lite_armenianstsketchwalk11?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.87	2026-04-05 12:29:37.468	6	4	Bishan
496	275381	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.872	2027-04-03 03:00:21.872	https://www.sgculturepass.gov.sg/events/275381?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.873	2026-04-05 12:29:37.468	6	4	Bishan
497	SOT2606 2a	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.874	2027-04-03 03:00:21.874	https://www.sgculturepass.gov.sg/events/SOT2606-2a?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.875	2026-04-05 12:29:37.469	6	4	Bishan
490	290009	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.858	2027-04-03 03:00:21.858	https://www.sgculturepass.gov.sg/events/290009?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.859	2026-04-05 12:29:37.465	6	4	Bishan
483	SOT2610 1a	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.844	2027-04-03 03:00:21.844	https://www.sgculturepass.gov.sg/events/SOT2610-1a?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.845	2026-04-05 12:29:37.471	6	4	Bishan
485	3P26C1AA	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.848	2027-04-03 03:00:21.848	https://www.sgculturepass.gov.sg/events/3P26C1AA?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.848	2026-04-05 12:29:37.472	6	4	Bishan
488	289351	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.853	2027-04-03 03:00:21.853	https://www.sgculturepass.gov.sg/events/289351?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.854	2026-04-05 12:29:37.473	6	4	Bishan
489	Lite Chambermusic2610	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.855	2027-04-03 03:00:21.855	https://www.sgculturepass.gov.sg/events/lite_chambermusic2610?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.855	2026-04-05 12:29:37.473	6	4	Bishan
492	576604	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.864	2027-04-03 03:00:21.864	https://www.sgculturepass.gov.sg/events/576604?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.865	2026-04-05 12:29:37.474	6	4	Bishan
501	RESO2026	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.884	2027-04-03 03:00:21.884	https://www.sgculturepass.gov.sg/events/RESO2026?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.884	2026-04-05 12:29:37.474	6	4	Bishan
486	275386	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.85	2027-04-03 03:00:21.85	https://www.sgculturepass.gov.sg/events/275386?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.85	2026-04-05 12:29:37.474	6	4	Bishan
487	EXT2604 1c	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.851	2027-04-03 03:00:21.851	https://www.sgculturepass.gov.sg/events/EXT2604-1c?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.852	2026-04-05 12:29:37.466	6	4	Bishan
491	Congyu0226	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.861	2027-04-03 03:00:21.861	https://www.sgculturepass.gov.sg/events/congyu0226?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.862	2026-04-05 12:29:37.466	6	4	Bishan
498	EOYF2025	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.876	2027-04-03 03:00:21.876	https://www.sgculturepass.gov.sg/events/EOYF2025?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.876	2026-04-05 12:29:37.469	6	4	Bishan
499	278644	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.878	2027-04-03 03:00:21.878	https://www.sgculturepass.gov.sg/events/278644?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.878	2026-04-05 12:29:37.469	6	4	Bishan
500	SWF25T29	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.879	2027-04-03 03:00:21.879	https://www.sgculturepass.gov.sg/events/SWF25T29?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.88	2026-04-05 12:29:37.47	6	4	Bishan
484	Burp0226	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.846	2027-04-03 03:00:21.846	https://www.sgculturepass.gov.sg/events/burp0226?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.847	2026-04-05 12:29:37.47	6	4	Bishan
77	Art of Nanyang Sauce	Where you will learn about the culture of Nanyang Sauce Awesome Knowledge and Skills you will Learn in this Program -Identify what is Umami taste and the 5 tastes -Uncover the Secrets of making traditional artisanal soy sauce -Find out about the history of Nanyang Sauce  -Have a taste of 5 of Nanyang Sauce's artisanal sauces -Discover the BIG difference between commercially produced soy sauce versus traditional handmade soy sauce -Learn techniques how to identify naturally fermented soy sauce -3 Hours LIVE Session with our 3rd Generation Sauce Master +A combination of Soy Sauce Discovery Tour + Sauce Appreciation Workshop +Learn about the Artisan Spirit + Mindfulness and Mental Wellness at Nanyang Sauce 1 set of 2 bottles of Mobile Nanyang Sauce Keychain retailing at $10 + 1 Sauce Legend Umami Ice Cream retailing at $6\nGenres: heritage, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $94	CULTURE	18 CHIN BEE AVENUE, Singapore 619940	1.33323212657385	103.71110897496	2025-09-06 00:00:00	2026-06-28 00:00:00	https://www.sgculturepass.gov.sg/events/lite_artofnanyangsauce0?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.369	2026-04-06 08:54:46.906	6	4	Boon Lay
593	Orchids & Our Heritage: A Singapore Story (Tanglin Mall)	Host hands-on orchid hybridization workshops, introducing youth to Singapore’s iconic orchid culture—from the Vanda Miss Joaquim to modern breeding techniques. Extending Singapore's Orchid Legacy.\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $94	CULTURE	TANGLIN MALL, 163 TANGLIN ROAD, Singapore 247933	1.30484344196915	103.823852794772	2026-05-09 00:00:00	2026-05-17 00:00:00	https://www.sgculturepass.gov.sg/events/lite_woonleng2026tanglinmall?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-04 07:10:32.82	2026-04-06 08:54:46.789	6	4	Orchard
190	J.I.A.K 99 Classic Hawker Tour with Chef's Table	Enjoy a 2-hours guided tour that takes you through four unique cultures and their food traditions. Engage with interactive displays, test your knowledge of Singapore’s kopi culture, and savour a variety of food samplers presented in a customized tingkat (tiffin carrier). Your experience includes creating your own sand art tile and a special jasmine wrist garland as souvenir. Lastly, complete your journey with us with a Chef's Table where you can make your own local hawker food with us.  Accessibility options: Touch/tactile Experience\nGenres: heritage, family-friendly, senior-friendly, accessibility-friendly\nCategory: General\nLanguage: English\nAccessibility: Touch/tactile experience\nPrice: From $50	CULTURE	SINGAPORE FLYER, 30 RAFFLES AVENUE, Singapore 039803	1.28907272663479	103.86292230709	2026-01-05 00:00:00	2026-06-04 00:00:00	https://www.sgculturepass.gov.sg/events/pkvn6go89?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.542	2026-04-06 08:54:46.867	6	4	Downtown Core
205	Roots of Wellness: The Heritage of Traditional Chinese Medicine	Discover the heritage of Traditional Chinese Medicine (TCM) in this 1.5-hour hands-on workshop. Trace its journey from ancient China to Singapore, where TCM became part of everyday life for early immigrants. Learn core concepts such as Yin-Yang balance, the Five Elements, and holistic wellness practices that have shaped local traditions.  Guided by experienced facilitators, you’ll practise simple hand exercises for circulation, try acupressure points for common ailments, and explore medicinal cuisine. Gain practical insights into how TCM continues to preserve health and cultural identity in Singapore.  Note: The workshop will be conducted either at Arts Resource Hub @ 42 Waterloo Street or a classroom at Waterloo Centre. Both locations are located within 3 mins walk from Bras Basah MRT Station Exit E and 5 mins walk from Bencoolen MRT Station Exit B. Participants will receive an email with the exact location at least three days before the workshop.\nGenres: heritage\nCategory: General\nLa	CULTURE	42 WATERLOO STREET, Singapore 187951	1.29839675246549	103.850923236615	2026-01-03 00:00:00	2026-06-20 00:00:00	https://www.sgculturepass.gov.sg/events/599907?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.564	2026-04-06 08:54:46.885	6	4	Museum
223	Living Heritage: Guided Sketching & Watercolour Journey into Singapore’s Peranakan Shophouses	Living Heritageis an immersive cultural workshop that delves into the rich tapestry of Singapore's Peranakan heritage through the lens of its iconic shophouses Participants will engage in hands-on sessions to paint their own iconic shophouse facade, guided by experienced artist. Through this creative journey, attendees will gain a deeper understanding of the historical and cultural significance of Peranakan motifs and architecture Participants will learn painting techniques, color palettes, and design elements characteristic of Peranakan art, and apply the learned techniques to create their own artwork under the guidance of an artist  Savor traditional afternoon tea of Peranakan Kuehs and Tea while admiring more than a 1,000 artifacts\nGenres: heritage, senior-friendly, couple-friendly\nCategory: General\nLanguage: English\nPrice: From $100	CULTURE	283 JOO CHIAT ROAD, Singapore 427537	1.31010196968724	103.902111041008	2026-03-22 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/619854?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.591	2026-04-06 08:54:46.912	6	4	Marine Parade
502	Lkc2015	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.886	2027-04-03 03:00:21.886	https://www.sgculturepass.gov.sg/events/lkc2015?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.886	2026-04-05 12:29:37.478	6	4	Bishan
503	Lite Smathepeoplesgraphicscore2026	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.89	2027-04-03 03:00:21.89	https://www.sgculturepass.gov.sg/events/lite_smathepeoplesgraphicscore2026?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.891	2026-04-05 12:29:37.479	6	4	Bishan
504	SWF25T51	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.894	2027-04-03 03:00:21.894	https://www.sgculturepass.gov.sg/events/SWF25T51?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.894	2026-04-05 12:29:37.48	6	4	Bishan
733	From Reel to Stage: The Art of Adaptation - Translating Stories Across Mediums	Tracing La Luna’s journey from the big screen to stage, this panel discussion explores the art and challenges of adaptation.	CULTURE	Singtel Waterfront Theatre at Esplanade (Level 2)	1.2898	103.8553	2026-04-18 12:30:00	2026-04-18 14:00:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/from-reel-to-stage-the-art-of-adaptation-translating-stories-across-mediums	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.693	2026-04-06 12:02:15.532	6	8	Singapore River
510	SFF26A04	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.907	2027-04-03 03:00:21.907	https://www.sgculturepass.gov.sg/events/SFF26A04?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.907	2026-04-05 12:29:37.481	6	4	Bishan
511	Plucked0226	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.908	2027-04-03 03:00:21.908	https://www.sgculturepass.gov.sg/events/plucked0226?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.909	2026-04-05 12:29:37.481	6	4	Bishan
512	Lite Collagewithjoannamaneckji1110	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.91	2027-04-03 03:00:21.91	https://www.sgculturepass.gov.sg/events/lite_collagewithjoannamaneckji1110?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.911	2026-04-05 12:29:37.481	6	4	Bishan
508	Lite Calligraphy25	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.903	2027-04-03 03:00:21.903	https://www.sgculturepass.gov.sg/events/lite_calligraphy25?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.904	2026-04-05 12:29:37.477	6	4	Bishan
225	Pottery Do-It-All	Unleash your inner artist with the Pottery Do-It-All session, a comprehensive three-hour introductory experience into the world of ceramics in Singapore. Located in the creative hub of Pearl's Hill Terrace, this workshop is designed specifically for beginners looking to get their hands dirty. You will enjoy a perfect blend of structure and creative freedom as you explore both wheel-throwing and hand-building techniques.  Experience the meditative thrill of the potter's wheel where you will attempt to create at least two unique pieces under expert guidance. Transition to hand-building to craft another one to two items, allowing you to truly express your personal style. This immersive session is an ideal bonding activity for friends or couples, proving that three hours flies by when you are having fun and learning a timeless craft.\nGenres: visualArts\nCategory: General\nLanguage: English\nPrice: From $88	CULTURE	195 PEARL'S HILL TERRACE, Singapore 168976	1.28401889471841	103.841554531024	2026-03-11 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/pmdj9qw3o?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.593	2026-04-06 08:54:46.914	6	4	Outram
505	Lite Urbansketching12	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.895	2027-04-03 03:00:21.895	https://www.sgculturepass.gov.sg/events/lite_urbansketching12?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.896	2026-04-05 12:29:37.482	6	4	Bishan
509	Psecmoi6n	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.905	2027-04-03 03:00:21.905	https://www.sgculturepass.gov.sg/events/psecmoi6n?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.906	2026-04-05 12:29:37.478	6	4	Bishan
506	292030	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.9	2027-04-03 03:00:21.9	https://www.sgculturepass.gov.sg/events/292030?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.9	2026-04-05 12:29:37.483	6	4	Bishan
507	560605	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.902	2027-04-03 03:00:21.902	https://www.sgculturepass.gov.sg/events/560605?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.902	2026-04-05 12:29:37.484	6	4	Bishan
230	Little Hands, Big Colours: The Intan Peranakan Tile Experience	Get ready for a fun, hands-on journey into the colourful world of the Peranakans! Perfect for families and children, this workshop combines creativity with culture in the heart by The Intan, Singapore’s award-winning Peranakan home museum.  Accessibility Options: Wheelchair accessible\nGenres: heritage, family-friendly, accessibility-friendly\nCategory: General\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $21.8	CULTURE	Singapore	1.3521	103.8198	2026-01-27 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/627937?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.601	2026-04-06 08:54:46.92	6	4	Bishan
734	Translating Shakespeare: From 'Macbeth' to Randai	Discover Dr Zizi’s unique process of translating Shakespeare into Malay, delving into meaning, rhythm, and cultural nuances.	CULTURE	Esplanade Rehearsal Studio (Meeting Point: Theatre Studio, Level 4, 15mins before start time)	1.2898	103.8553	2026-04-18 13:00:00	2026-04-18 14:30:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/translating-shakespeare-from-macbeth-to-randai	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.7	2026-04-06 12:02:15.533	6	8	Singapore River
735	Ikan Kekek: Small Fish, Big Dreams	Blending storytelling and Malay dance, little ones are invited to join this interactive adventure following a tiny fish who learns about the values of courage, friendship and more.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-18 14:30:00	2026-04-18 15:00:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/ikan-kekek-small-fish-big-dreams	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.707	2026-04-06 12:02:15.534	6	8	Singapore River
291	621771	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2025-11-29 16:00:00	2026-11-22 15:59:59	https://www.sgculturepass.gov.sg/events/621771?lang=en	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.691	2026-04-05 12:29:37.485	6	4	Bishan
297	Acrylic Floral Painting - Paint A Bloom	Acrylic Floral Painting – Paint A BloomTake a break from the everyday and enjoy a relaxing, creative experience with Acrylic Floral Painting – Paint A Bloom. This adult-friendly workshop invites participants to explore the beauty of floral art while discovering how contemporary artists use colour, texture, and expressive brushwork to bring nature-inspired subjects to life.  Inspired by the works of Singapore artists, this session offers an opportunity to appreciate how flora and natural elements continue to influence Singapore’s vibrant visual arts scene.  Whether you are looking to try something new, spend a meaningful afternoon with friends, or simply unwind through art, this workshop provides a welcoming space to connect with creativity. Participants will leave with their own completed floral artwork and a deeper appreciation of acrylic painting as a contemporary art form.  No prior art experience is required. All materials will be provided. Perfect for adults who enjoy creative act	CULTURE	Singapore	1.3521	103.8198	2026-03-20 16:00:00	2026-12-27 15:59:59	https://www.sgculturepass.gov.sg/events/lite_paintabloom123	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.7	2026-04-05 12:29:37.485	6	4	Bishan
302	Malay KamPUng Heritage Walk	Step into the living heritage of Pulau Ubin through the Malay KamPUng Heritage Walk, a descendant-led journey that brings you into the heart of Singapore's last surviving Malay village. The walk is designed by Syazwan—or Wan—a direct descendant of the Ubin Orang Pulau—the Malay islander community that once called Ubin home, through his maternal lineage  This 2.5 hour guided walk covers roughly 5km in total, gently taking you through the places that continue to hold deep meaning for the Ubin Orang Pulau. Grounded in lived cultural and natural heritage, as well as personal memory, this experience invites you to reconnect stories with place, weaving together history and landscape in a way that reflects and honours the cultural identity of the Ubin Orang Pulau community\nPrice: 100\nLanguage: English\nCategories: family-friendly, senior-friendly\nKeywords: heritage	CULTURE	Singapore	1.3521	103.8198	2026-02-10 16:00:00	2026-12-31 15:59:59	https://www.sgculturepass.gov.sg/events/656664	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.707	2026-04-05 12:29:37.486	6	4	Bishan
523	NUTCRCKR	Imported from SG Culture Pass sitemap (metadata-limited due to source anti-bot protection).	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.943	2027-04-03 03:00:21.943	https://www.sgculturepass.gov.sg/events/NUTCRCKR	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.944	2026-04-05 12:29:37.487	6	4	Bishan
517	Cmat1025	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.929	2027-04-03 03:00:21.929	https://www.sgculturepass.gov.sg/events/cmat1025?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.93	2026-04-05 12:29:37.487	6	4	Bishan
521	Pg9d1	Imported from SG Culture Pass sitemap (metadata-limited due to source anti-bot protection).	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.939	2027-04-03 03:00:21.939	https://www.sgculturepass.gov.sg/events/pg9d1	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.939	2026-04-05 12:29:37.488	6	4	Bishan
519	573221	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.933	2027-04-03 03:00:21.933	https://www.sgculturepass.gov.sg/events/573221?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.933	2026-04-05 12:29:37.49	6	4	Bishan
513	269915	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.912	2027-04-03 03:00:21.912	https://www.sgculturepass.gov.sg/events/269915?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.912	2026-04-05 12:29:37.49	6	4	Bishan
514	556255	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.915	2027-04-03 03:00:21.915	https://www.sgculturepass.gov.sg/events/556255?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.915	2026-04-05 12:29:37.49	6	4	Bishan
520	AVATAR25	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.936	2027-04-03 03:00:21.936	https://www.sgculturepass.gov.sg/events/AVATAR25?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.936	2026-04-05 12:29:37.491	6	4	Bishan
516	Sgiff2025 Sg Panorama Short 3	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.925	2027-04-03 03:00:21.925	https://www.sgculturepass.gov.sg/events/sgiff2025-sg-panorama-short-3?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.926	2026-04-05 12:29:37.491	6	4	Bishan
737	Rock-Eid with Nana Karia & Friends	Sing along to songs that will take you on a rock-filled trip down memory lane.	CULTURE	DBS Foundation Outdoor Theatre at Esplanade	1.2898	103.8553	2026-04-18 19:00:00	2026-04-18 19:45:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/rock-eid-with-nana-karia-and-friends	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.722	2026-04-06 12:02:15.536	6	8	Singapore River
739	Pentas Barbarik: Live @ Esplanade Singapore	Witness an electrifying night as renowned rock band Barbarik presents a special concert titled Pentas Barbarik: Live @ Singapore.	CULTURE	Esplanade Concert Hall	1.2898	103.8553	2026-04-18 19:30:00	2026-04-18 21:30:00	https://www.esplanade.com/whats-on/2026/pentas-barbarik-live-esplanade-singapore	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.736	2026-04-06 12:02:15.539	6	8	Singapore River
522	551131	Imported from SG Culture Pass sitemap (metadata-limited due to source anti-bot protection).	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.942	2027-04-03 03:00:21.942	https://www.sgculturepass.gov.sg/events/551131	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.942	2026-04-05 12:29:37.488	6	4	Bishan
740	The Trees & The Wild	Don’t miss this Asia-exclusive concert by one of Indonesia’s most quietly influential alternative bands.	CULTURE	Esplanade Annexe Studio	1.2898	103.8553	2026-04-18 19:30:00	2026-04-18 22:00:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/the-trees-and-the-wild	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.744	2026-04-06 12:02:15.54	6	8	Singapore River
518	571771	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.931	2027-04-03 03:00:21.931	https://www.sgculturepass.gov.sg/events/571771?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.931	2026-04-05 12:29:37.489	6	4	Bishan
38	Everyone Can Take Wow Pictures (One Punggol)	Everyone Can Take Wow Pictures is a beginner-friendly mobile photography workshop that focuses on seeing rather than equipment.  Using only a smartphone, participants will learn the fundamentals of lighting, framing, and simple editing techniques to create WOW pictures.  The session is taught by Tan Chin Hock, award-winning photographer and inspiring founder of the social enterprise Holdinghands Studio. Chin Hock has taught over 1,000 learners, with an average 4.9-star Google rating, and  is known for his engaging, practical, and confidence-building teaching style.  Through guided examples and hands-on practice, participants will learn how intentional observation and simple creative choices can create compelling images.  No prior photography experience is required, and no technical knowledge is assumed. The emphasis is on practical skills that participants can immediately apply in their daily lives using the phone they already own. It also introduces participants to local art, encourag	CULTURE	ENABLING SERVICES HUB (ESH) @ PUNGGOL, 1 PUNGGOL DRIVE, Singapore 828629	1.4086677649755	103.905220612757	2026-04-18 00:00:00	2026-04-18 00:00:00	https://www.sgculturepass.gov.sg/events/lite_everyonecantakewowpictures1punggol?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.312	2026-04-06 08:54:46.665	6	4	Punggol
741	Nusantara in the Kitchen: The Ancient Art Of Herbal Healing (Demo)	Learn more about traditional Nusantara herbal medicine, jamu, in this interactive sensory workshop.	CULTURE	Esplanade Black Room	1.2898	103.8553	2026-04-19 11:00:00	2026-04-19 12:30:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/nusantara-in-the-kitchen-the-ancient-art-of-herbal-healing-demo	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.752	2026-04-06 12:02:15.541	6	8	Singapore River
742	Parent-Child Workshop: Mask Making with Papermoon Puppet Theatre	Create your own mask from recycled cardboard, with the guidance of Papermoon Puppet Theatre!	CULTURE	Esplanade Rehearsal Studio (Meeting Point: Theatre Studio, Level 4, 15mins before start time)	1.2898	103.8553	2026-04-19 11:00:00	2026-04-19 12:30:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/parent-child-workshop-mask-making-with-papermoon-puppet-theatre	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.76	2026-04-06 12:02:15.542	6	8	Singapore River
743	Malam Minggu: Addy & Syurga	New-generation singer-songwriters Syurga Jeffrey and Addylatif unite for a captivating evening of emotive storytelling, lush melodies, and raw acoustic vulnerability.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-19 18:30:00	2026-04-19 19:00:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/malam-minggu-addy-and-syurga	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.771	2026-04-06 12:02:15.543	6	8	Singapore River
744	Remix: Zapin Battle	Three performances trace zapin’s journey from Arab roots to modern sounds in a battle-inspired showcase of heritage, evolution and rhythm.	CULTURE	DBS Foundation Outdoor Theatre at Esplanade	1.2898	103.8553	2026-04-19 19:00:00	2026-04-19 19:45:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/remix-zapin-battle	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.778	2026-04-06 12:02:15.544	6	8	Singapore River
237	Ubin and Kelong: Singapore’s Hidden Heritage	Rediscover the almost-forgotten heritage of Singapore, when fishing villages and wooden kampong houses were once a common sight. This unique experience lets you experience a sliver of the past—from the Kampongs on Pulau Ubin to the slowly-diminishing Kelongs (floating fish farms) that dot the waters.    Together with local tour guides, we’ll take a nostalgic bumboat ride to Pulau Ubin. Hear fascinating stories about its history, gain insights into kampong life and learn more about the island’s thriving biodiversity. After the guided tour, another short boat ride will take us to the last surviving kelong restaurant for a sampling brunch menu of freshly-caught fish and more. You also have the rare opportunity to buy fresh fish from the farm! Learn about Singapore’s offshore fish farms and their sustainability efforts, and soak in the panoramic views. Along the way, we’ll reflect on important topics such as preserving the cultural heritage in Singapore, and the fine balancing act of tradi	CULTURE	CHANGI POINT FERRY TERMINAL, 51 LORONG BEKUKONG, Singapore 499172	1.39086526629426	103.987583561151	2025-12-03 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/297493?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.611	2026-04-06 08:54:46.927	6	4	Changi
72	华语经典魔幻剧《绿野仙踪》(The Wizard of Oz)	Dorothy enters the magical Land of Oz in a desperate attempt to save her grandmother’s life. Along her journey, she meets the Scarecrow without a brain, the Tin Man without a heart, and the Cowardly Lion. Together they face many challenges and ultimately help one another achieve their dreams.  This production blends local educational values with a reimagined Western classic. Through vivid storytelling and engaging performances, it aims to spark children’s interest in Mandarin and showcase the true charm and purpose of theatre.  Accessibility options: Wheelchair accessible\nGenres: theatre, family-friendly, senior-friendly, accessibility-friendly, couple-friendly\nCategory: TBA\nLanguage: Mandarin\nAccessibility: Wheelchair accessible\nPrice: From $28	CULTURE	SINGAPORE CHINESE CULTURAL CENTRE, 1 STRAITS BOULEVARD, Singapore 018906	1.27582919242099	103.849576388626	2026-04-24 00:00:00	2026-04-26 00:00:00	https://www.sgculturepass.gov.sg/events/wizard0426?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.361	2026-04-06 08:54:46.715	6	4	Downtown Core
261	Seascape Knife Painting Workshop	In this workshop, participants will learn to paint sea and sky scenes using palette knives and acrylics. They will explore techniques such as creating texture and layering colours to capture movement and depth. With step-by-step guidance, the session equips participants with practical painting skills while encouraging creative expression in a relaxed and supportive environment.  This is a beginner-friendly guided session; no prior art experience is required! All workshop art materials will be provided.  Complimentary drinks available: packet drinks, bottled water, and instant tea or coffee.  About the Instructor Jae Tay is the founder of Artify Studio and a passionate educator with over 15 years of teaching experience. Since 2014, she has guided countless beginners through accessible and enjoyable art sessions focusing on soft guidance, creative exploration, and building confidence. Her warm, down-to-earth teaching style has cultivated a loyal community who value the studio's welcoming	CULTURE	HOPE CHURCH SINGAPORE, 200 JALAN SULTAN, Singapore 199018	1.30397881313463	103.861554245252	2025-11-08 00:00:00	2026-07-18 00:00:00	https://www.sgculturepass.gov.sg/events/lite_seascape1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.646	2026-04-06 08:54:46.953	6	4	Rochor
594	Nanyang Tea Experiential Tour - Maritime Edition	Nanyang Tea Experiential Tour – Maritime Series is a 90-minute immersive heritage programme that traces the development of Nanyang tea culture through the lens of maritime trade, migration, and port-city life in Southeast Asia.  Positioning Singapore as a historic entrepôt, the programme explores how tea travelled by sea from China into the Nanyang region, and how climate, trade conditions, and migrant communities shaped the distinctive roasting, blending, ageing, and brewing styles associated with Nanyang tea.\nGenres: heritage, family-friendly, senior-friendly, couple-friendly\nCategory: General\nLanguage: English\nPrice: From $46	CULTURE	KRETA AYER CONSERVATION AREA, 36A MOSQUE STREET, Singapore 059514	1.28375624003915	103.845141889211	2026-05-13 00:00:00	2026-05-20 00:00:00	https://www.sgculturepass.gov.sg/events/lite_nytmari1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-04 07:10:32.83	2026-04-06 08:54:46.796	6	4	Singapore River
247	UV Resin Koi Pond Painting	In this hands-on workshop, you’ll create a miniature koi pond diorama using UV resin, paints, and a ceramic dish!  Learn how to layer and cure UV resin, painting on each level to build depth and a 3D effect. You’ll add elements like koi fish, lily pads, pebbles, and flowers—each one hand-painted and thoughtfully placed to reflect your style or story. Koi ponds are known in many Asian cultures to symbolise peace, resilience, and good fortune, making this a meaningful craft to gift or keep  The session is beginner-friendly and guided step-by-step, perfect for a relaxing solo experience or a bonding activity with friends  All materials are included, and you’ll leave with a beautiful, personalised keepsake that captures the calm and beauty of a pond—without any of the upkeep!\nGenres: visualArts, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $60	CULTURE	YO:HA @ PEARL'S HILL, 201 PEARL'S HILL TERRACE, Singapore 168977	1.28482093559587	103.840993750269	2025-09-02 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/550784?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.625	2026-04-06 08:54:46.936	6	4	Outram
93	Stained Glass Soldering	Step into the timeless craft of stained glass, an art that has illuminated sacred spaces and homes for centuries. In this workshop, you’ll create your own colourful glass piece while learning the cultural history and core techniques behind glass soldering. By the end, you’ll take home a completed artwork that reflects your creativity.  Reservation Procedure • After purchasing a ticket, please confirm your reservation directly with the operator via WhatsApp (+65 9070 2238). Failure to do so may result in a void ticket. • Kindly obtain final confirmation with the operator directly and provide your e-ticket's bar code. • Bookings must be made at least 1 week in advance. • Bookings are final and are not eligible for rescheduling. Cancellation Policy • No cancellations or refunds.  What to Expect 1.        Welcome & Intro (10 mins) A brief history of stained glass: its origins, cultural role, and modern revival. 2.        Choose Your Design (5 mins) Select from fixed patterns, with some des	CULTURE	PERFECT ONE, 1 GENTING LINK, Singapore 349518	1.32865384664393	103.873865241259	2025-12-03 00:00:00	2026-04-30 00:00:00	https://www.sgculturepass.gov.sg/events/lite_hakkostainedglass1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.391	2026-04-06 08:54:46.736	6	4	Toa Payoh
348	Digital Art Painting with Procreate Workshop in Singapore	Create, design, and print your own custom stickers in this fun, beginner-friendly digital art workshop! Learn the basics of digital drawing using an iPad and apple pencil, then turn your artwork into real stickers!  Guided step-by-step by an experienced instructor, you’ll explore simple drawing tools, colours, and layouts. Your designs will be printed and cut into beautiful stickers and shipped directly to your home. No prior experience needed—just bring your creativity. Perfect for kids, adults, families, and first-time digital artists.  Accessibility options: Wheelchair accessible\nGenres: theatre, family-friendly, senior-friendly, accessibility-friendly, couple-friendly\nCategory: General\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $64	CULTURE	B CENTRAL, 994 BENDEMEER ROAD, Singapore 339943	1.31976779421033	103.86508483849	2026-04-04 00:00:00	2026-09-27 00:00:00	https://www.sgculturepass.gov.sg/events/623256?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-03 03:00:21.464	2026-04-06 08:54:46.979	6	4	Kallang
590	Echoes of the Forbidden Hill	A Dance Drama Bridging 13th Century Temasek and Modern Singapore.  Echoes of the Forbidden Hill is a dance drama that journeys across centuries, transporting audiences from present-day archaeological excavations to the thriving 13th century port settlement of Temasek.  Set against the enigmatic backdrop of Fort Canning Hill - once known as the Forbidden Hill - the production unfolds through the eyes of modern archaeologists who are mysteriously drawn back in time. Beneath the earth they study lies a forgotten world: a bustling maritime hub sustained by the sacred spring known as “Pancur”. This life-giving source of fresh water nourished passing ships, supported trade, and anchored Temasek’s emergence as a vital trading settlement in the region.  Through evocative choreography and immersive staging, the dance drama reveals how water shaped destiny. The Forbidden Spring becomes both a literal and symbolic lifeline - sustaining sailors, merchants, and settlers whose exchanges brought Chin	CULTURE	CENTRAL PUBLIC LIBRARY, 100 VICTORIA STREET, Singapore 188064	1.29743229408405	103.854071363949	2026-04-25 00:00:00	2026-04-25 00:00:00	https://www.sgculturepass.gov.sg/events/echoes0426?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-04 07:10:32.683	2026-04-06 08:54:46.693	6	4	Museum
267	(Pottery workshop) Wheel Thrown Tableware	Unleash your creativity in the heart of Singapore with an immersive wheel-thrown pottery workshop. Guided by an expert instructor, you will learn the foundational techniques of ceramic art while crafting your own unique set of tableware. Whether you are a complete novice or looking to refine your skills, this hands-on session offers a therapeutic escape into the world of clay.  During this 2.5-hour experience, you will create a personalized bowl, plate, and teacup using professional pottery wheels.\nGenres: visualArts, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $100	CULTURE	TRIVEX, 8 BURN ROAD, Singapore 369977	1.33578618642652	103.885510272428	2026-02-14 00:00:00	2026-08-08 00:00:00	https://www.sgculturepass.gov.sg/events/pvpsujh4b?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.654	2026-04-06 08:54:46.959	6	4	Geylang
268	The Art & Soul of Beaded Shoes	Hidden in every glittering bead and careful stitch of a Kasut Manik is a love letter from the past - a story of culture, craftsmanship, and quiet resilience.Worn proudly by the Peranakan ladies, these beaded shoes are more than just beautiful accessories; they are heirlooms of identity, crafted with patience, adorned with symbolism, and passed down through generations.Each pair is a canvas of delicate artistry of vibrant birds, blooming peonies, and mythical creatures, all meticulously formed using tiny glass beads and fine thread, often by hand over many painstaking hours. In a world that moves fast, the Kasut Manik invites us to slow down, to be mindful, to admire, and to connect with heritage in a tangible, heartfelt way, one bead at a time.When we honour these shoes, we honour the women who made them — their artistry, their stories, and their silent strength. In each pair lives the spirit of sustainability too: did you know these shoes can bere-shoedup to three times, allowing the 	CULTURE	111 EAST COAST ROAD, Singapore 428801	1.30584898967439	103.904453626826	2025-11-01 00:00:00	2026-08-15 00:00:00	https://www.sgculturepass.gov.sg/events/lite_theartandsoulofbeadedshoes1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.656	2026-04-06 08:54:46.96	6	4	Marine Parade
44	Danz People Recital 2026 presents ‘What Leaves Us, Stays.’	“What Leaves Us, Stays.” is a street dance production featuring a cast of over 100 dancers and choreographers, co-directed by Zamrey (Singapore) and Joseph Tumbali Jr. (Philippines).  Accessibility options: Wheelchair accessible\nGenres: dance, family-friendly, senior-friendly, accessibility-friendly, couple-friendly\nCategory: 6 and Above\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $37	CULTURE	GATEWAY THEATRE, 3615 JALAN BUKIT MERAH, Singapore 159461	1.28397485059772	103.816599258534	2026-04-19 00:00:00	2026-04-19 00:00:00	https://www.sgculturepass.gov.sg/events/DPRE2026?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.321	2026-04-06 08:54:46.676	6	4	Bukit Merah
745	Adrian Khalif	Be swept away by the soulful charm of Indonesian R&B sensation, Adrian Khalif!	CULTURE	Esplanade Annexe Studio	1.2898	103.8553	2026-04-19 20:00:00	2026-04-19 21:30:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/adrian-khalif	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.784	2026-04-06 12:02:15.545	6	8	Singapore River
751	Fase, Four Movements to the Music of Steve Reich	Don’t miss this seminal work by Anne Teresa De Keersmaeker, a hypnotic, minimalist masterpiece that set the blueprint for choreographing movement in dialogue with music.	CULTURE	Singtel Waterfront Theatre at Esplanade	1.2898	103.8553	2026-04-23 19:30:00	2026-04-23 20:30:00	https://www.esplanade.com/whats-on/festivals-and-series/series/dans-focus/events/fase-four-movements-to-the-music-of-steve-reich	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.825	2026-04-06 12:02:15.551	6	8	Singapore River
752	Schubert's Song, The Trout	Inspired by the countryside of Austria, Schubert embraced into a quintet in his popular song ‘The Trout’!	CULTURE	Esplanade Recital Studio	1.2898	103.8553	2026-04-24 10:00:00	2026-04-24 11:00:00	https://www.esplanade.com/whats-on/2026/schuberts-song-the-trout	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.832	2026-04-06 12:02:15.552	6	8	Singapore River
240	Wonderland Upside Down	Step into a world of whimsy and wonder as we elevate our artistry to new heights. You're invited to take a trip down the rabbit hole and be transported to an alternate reality where nothing is as it seems and everything is topsy-turvy! Spend an evening journeying through a series of wondrous rooms, each featuring its own mind-boggling dish, captivating characters, and interactive workshops in our new secret venue.  The first 5 Coffee Meets Bagel couples get an additional one drink per guest, and additional merchandise per couple, redeemable with SG Culture Pass credits. Find out more in the Coffee Meets Bagel app and their social media platforms.\nGenres: theatre, couple-friendly\nCategory: General\nLanguage: English\nPrice: From $133	CULTURE	Singapore	1.3521	103.8198	2025-09-17 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/144171?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.615	2026-04-06 08:54:46.929	6	4	Bishan
746	Aika Aili	Sister duo, Aika and Aili perform originals and put their own spin on covers of songs by Taylor Swift, Ed Sheeran and more.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-20 18:45:00	2026-04-20 19:15:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/aika-aili	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.79	2026-04-06 12:02:15.546	6	8	Singapore River
747	hello, i am	Through an intimate glimpse into the life of an 18-year-old singer-songwriter, Micaella’s repertoire of original songs illuminates self-discovery, healing and vulnerability.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-21 18:45:00	2026-04-21 19:15:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/hello-i-am	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.796	2026-04-06 12:02:15.547	6	8	Singapore River
748	Jacarys from Temasek Polytechnic Music Vox	Join TP Music Vox’s band Jacarys as they present a soulful acoustic set of chill favourites and Music Vox originals.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-22 18:45:00	2026-04-22 19:15:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/jacarys-from-temasek-polytechnic-music-vox	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.804	2026-04-06 12:02:15.548	6	8	Singapore River
749	Roald Dahl's The BFG	Roald Dahl’s The BFG comes alive on stage in Singapore – a magical theatre production filled with big dreams and giant adventures.	CULTURE	Esplanade Theatre	1.2898	103.8553	2026-04-22 19:00:00	2026-04-22 20:30:00	https://www.esplanade.com/whats-on/2026/roald-dahls-the-bfg	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.811	2026-04-06 12:02:15.549	6	8	Singapore River
750	Concord Primary School Choir	Celebrate timeless music with Concord Primary School Choir as they present pieces from classic soundtracks and cultural folk tunes	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-23 18:45:00	2026-04-23 19:15:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/concord-primary-school-choir	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.818	2026-04-06 12:02:15.55	6	8	Singapore River
275	An Esplanade Production PLAYtime! 2026 The Amazing Sarong	Isn’t a sarong just a big piece of cloth? Not for Nora and Adi! When their mother hands them her sarong, the siblings discover that this seemingly ordinary fabric can transform into anything their imagination allows. From sails to secret hideouts, costumes to capes, the sarong takes them on a playful adventure filled with surprises, laughter and new encounters. What amazing things will Nora and Adi discover next? Join us for a delightful performance that brings this beloved story to life on stage. Together, children and their grown-ups can celebrate the joy of play, the strength of family bonds, and the extraordinary possibilities hidden in everyday things. Adapted from the book The Amazing Sarong by Quek Hong Shin, published by Epigram Books.   PIP says  This is a performance that encourages children to see the extraordinary in the everyday. As Nora and Adi discover new adventures with the sarong, children learn to notice and care for the feelings of others, building empathy and posit	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-08-14 00:00:00	2026-08-30 00:00:00	https://www.sgculturepass.gov.sg/events/sarong0826?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.666	2026-04-06 08:54:46.966	6	4	Singapore River
64	Journey of Comic-making	Ink Fusion welcomes participants to our studio space, shared alongside internationally-acclaimed, homegrown comic publisher TCZ Studio. Set foot into an actual comic studio and explore historical pieces and Singapore Comics titles that have helped shape the local comic scene through our guided art tour.   Regardless if you are new to drawing, manga, anime art, or comic illustration, our art instructors will guide you through visual literacy concepts and demonstrate how to conceptualise, storyboard, draw and ink a single comic panel from blank paper.    Our drawing workshop instructors will customise the art experience to best match participants' individual pace and skill levels, covering fundamental drawing techniques used in comic and manga creation.   Accessibility Options: Wheelchair Accessible\nGenres: visualArts, literaryArts, family-friendly, accessibility-friendly\nCategory: General\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $48	CULTURE	ALJUNIED INDUSTRIAL COMPLEX, 623 ALJUNIED ROAD, Singapore 389835	1.32490843090547	103.879384055577	2026-01-05 00:00:00	2026-04-25 00:00:00	https://www.sgculturepass.gov.sg/events/627944?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.35	2026-04-06 08:54:46.704	6	4	Geylang
173	Qin Li-Wei Plays Shostakovich • Mahler 7	The Orchestra of the Music Makers presents an evening of powerful 20th century repertoire featuring world-renowned cellist Qin Li-Wei and conductor Alexandre Bloch, former Music Director of the Orchestre National de Lille.   Qin Li-Wei, laureate of the Tchaikovsky and Naumburg competitions, performs Shostakovich's Cello Concerto No. 1, a deeply personal work featuring the composer's musical signature and virtuosic writing. The orchestra tackles Mahler's epic Symphony No. 7 “Song of the Night”, a journey from darkness to light showcasing the composer's most adventurous orchestration, featuring mandolin, guitar, cowbell and tenor horn.   Experience two towering masterworks in one unforgettable concert.  FEATURING Orchestra of the Music Makers  Alexandre Bloch, conductor Qin Li-Wei, cello  PROGRAMME DMITRI SHOSTAKOVICH – Cello Concerto No. 1 in E-flat Major, Op. 107 GUSTAV MAHLER – Symphony No. 7\nGenres: music, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: Fr	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-05-29 00:00:00	2026-05-29 00:00:00	https://www.sgculturepass.gov.sg/events/mahler0526?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.517	2026-04-06 08:54:46.842	6	4	Singapore River
755	Kahchun Wong's Pictures at an Exhibition	The SSO is joined by musicians of the Singapore Chinese Orchestra in this cross genre collaboration.	CULTURE	Esplanade Concert Hall	1.2898	103.8553	2026-04-24 19:30:00	2026-04-24 21:30:00	https://www.esplanade.com/whats-on/2025/kahchun-wongs-pictures-at-an-exhibition	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.852	2026-04-06 12:02:15.555	6	8	Singapore River
245	Blueprints of You: Cyanotype Printing Workshop	In this 1.5-hour workshop, participants will dive into the art of cyanotype printing—an early photographic process that uses sunlight to create vivid blue-and-white prints. The session begins with a short introduction to the history and science of cyanotype, followed by a demonstration of how to prepare and coat UV-sensitive paper or fabric. Participants will then design their compositions using natural objects, photos and cutouts. These are exposed to sunlight and rinsed to reveal striking blue designs. The final prints will be transferred onto canvas tote bags, making each piece a wearable work of art.\nGenres: visualArts, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $50	CULTURE	YO:HA @ PEARL'S HILL, 201 PEARL'S HILL TERRACE, Singapore 168977	1.28482093559587	103.840993750269	2025-09-02 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/555814?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.622	2026-04-06 08:54:46.934	6	4	Outram
753	Evening Lounge with Gaston Liew	Come and unwind with Gaston for an evening of feel-good music including popular cover songs and unreleased originals.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-24 18:45:00	2026-04-24 19:15:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/evening-lounge-with-gaston-liew	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.839	2026-04-06 12:02:15.553	6	8	Singapore River
754	Reel, Bow, Strings!	From screen to stage, the St. Margaret’s String Ensemble brings your favourite film soundtracks to life on stage!	CULTURE	DBS Foundation Outdoor Theatre at Esplanade	1.2898	103.8553	2026-04-24 19:15:00	2026-04-24 19:45:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/reel-bow-strings	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.845	2026-04-06 12:02:15.554	6	8	Singapore River
756	Fase Masterclass by Tale Dolven (Intermediate)	Explore the choreographic structures that underpin the seminal work, Fase, Four Movements to the Music of Steve Reich.	CULTURE	Esplanade Rehearsal Studio (Meeting point: Theatre Studio Entrance, Level 4, 15mins before start time)	1.2898	103.8553	2026-04-25 11:00:00	2026-04-25 13:00:00	https://www.esplanade.com/whats-on/festivals-and-series/series/dans-focus/events/fase-masterclass-by-tale-dolven-intermediate	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.858	2026-04-06 12:02:15.556	6	8	Singapore River
838	Coding School for Kids Near Me: Roblox Coding Trial Classes (Ages 9–19)	Roblox Coding Trial Classes – Beginner-friendly game design and coding classes for kids aged 9–19	CULTURE	Online	1.3521	103.8198	2026-04-04 00:00:00	2027-04-05 03:03:23.968	https://www.eventbrite.sg/e/coding-school-for-kids-near-me-roblox-coding-trial-classes-ages-919-tickets-1983662727617	CANCELLED	GOVERNMENT_API	2026-04-05 03:03:23.968	2026-04-05 12:29:37.508	6	5	Bishan
841	Coding School for Kids Near Me: Roblox Coding Trial Classes (Ages 9–19)	Roblox Coding Trial Classes – Beginner-friendly game design and coding classes for kids aged 9–19	CULTURE	151B Thomson Road, Singapore, Singapore 307606, Singapore	1.31812370721176	103.843898884933	2026-02-28 03:00:00	2026-12-19 04:00:00	https://www.eventbrite.sg/e/coding-school-for-kids-near-me-roblox-coding-trial-classes-ages-919-tickets-1983602725148?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-05 03:03:24.091	2026-04-05 12:29:37.509	6	5	Novena
842	DOUBLE FANTASY – CRYSTAL BOWLS + RAV VAST SOUND MEDITATION	Lie down and chill with the soothing sounds of the alchemy crystal bowls and dreamy RAV vast.	CULTURE	2B Stanley Street, Singapore, 068721, Singapore	1.27983487395632	103.847617124864	2024-02-11 06:00:00	2026-12-27 07:00:00	https://www.eventbrite.sg/e/double-fantasy-crystal-bowls-rav-vast-sound-meditation-tickets-812196249847?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-05 03:03:24.098	2026-04-05 12:29:37.51	6	5	Downtown Core
452	Stories of the Sea – Singapore's Intertidal Heritage Tour	Discover the hidden world of Singapore’s shores at low tide on this interactive guided intertidal experience. Observe native marine life in their natural habitat and learn how these fascinating creatures adapt to survive the changing tides  Through engaging storytelling and hands-on exploration, you’ll also uncover stories of Singapore’s rich coastal heritage and gain a deeper appreciation for our marine ecosystems\nGenres: heritage, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $44	CULTURE	260 NICOLL DRIVE, Singapore 498991	1.39150327637283	103.990385050751	2026-04-05 00:00:00	2026-04-18 00:00:00	https://www.sgculturepass.gov.sg/events/556102?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-03 03:00:21.775	2026-04-06 08:54:46.672	6	4	Changi
840	The Art Of 牛腩面	.	CULTURE	767 Upper Serangoon Road, #02-11 Spazio@Kovan, Singapore, 534635, Singapore	1.3521	103.8198	2026-04-19 06:30:00	2026-04-19 10:30:00	https://www.eventbrite.sg/e/the-art-of-tickets-1983868965480	CANCELLED	GOVERNMENT_API	2026-04-05 03:03:24.018	2026-04-05 12:29:37.508	6	5	Bishan
839	DOUBLE FANTASY – CRYSTAL BOWLS + RAV VAST SOUND MEDITATION	Lie down and chill with the soothing sounds of the alchemy crystal bowls and dreamy RAV vast.	CULTURE	2B Stanley Street, Singapore, 068721, Singapore	1.27983487395632	103.847617124864	2026-04-05 06:00:00	2026-04-05 07:00:00	https://www.eventbrite.sg/e/double-fantasy-crystal-bowls-rav-vast-sound-meditation-tickets-1971596671719	CANCELLED	GOVERNMENT_API	2026-04-05 03:03:23.99	2026-04-05 12:29:37.51	6	5	Downtown Core
157	Big Bus Singapore Hop On Hop Off Tour (Open-Top)	Discover Singapore’s rich cultural and historical heritage on board the 70-minute Open Top Big Bus Tours Heritage Route. Explore the distinctive cultures and Singapore's traditional ethnic neighbourhoods - Chinatown, Kampong Glam and Little India. Our tour features pre-recorded on board commentary available in seven languages, sharing facts and stories about Singapore's fascinating history, culture and architecture.  Take a journey through these historical quarters and experience a captivating blend of the old and the new that defines Singapore.\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $37	CULTURE	GOLDEN VILLAGE (GV SUNTEC CITY), 3 TEMASEK BOULEVARD, Singapore 038983	1.29485990186642	103.860333693777	2025-11-25 00:00:00	2026-05-23 00:00:00	https://www.sgculturepass.gov.sg/events/618624?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.494	2026-04-06 08:54:46.822	6	4	Rochor
602	Pasar To Hawker	Come explore Chinatown in a deep dive into Cantonese cuisine and culture.   Start off at Chinatown Complex wet market, an interesting market that caters heavily to the Cantonese community. Expect to see tons of groupers and live fish, before having your nose infiltrated by the smells from the dried seafood stalls that sell ingredients for Cantonese soups. Head over to Hong Lim Complex to get schooled on Cantonese style tze char by Debbie, a fourth generation hawker from Tang Kay Kee Fish Head Bee Hoon. We round things off with a very tasty lunch starring snakehead fish.  This tour covers both the fresh and dried produce section of the Chinatown Complex wet market before embarking on a tour of a hawker stall at Hong Lim Complex, complete with lunch and stories from Debbie.\nGenres: heritage, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $100	CULTURE	Singapore	1.3521	103.8198	2026-02-15 00:00:00	2026-07-01 00:00:00	https://www.sgculturepass.gov.sg/events/651959?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-04 07:10:33.021	2026-04-06 08:54:46.94	6	4	Bishan
712	In The Pocket with RHockerfellas	Groove with RHockerfellas across two sets filled with everything from high-energy tunes to smooth atmospheric sounds across funk, R&B and pop.	CULTURE	DBS Foundation Outdoor Theatre at Esplanade	1.2898	103.8553	2026-04-12 19:15:00	2026-04-12 19:45:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/in-the-pocket-with-rhockerfellas	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.547	2026-04-06 12:02:15.506	6	8	Singapore River
255	Monopoly: HIDDEN Singapore – a real-life Neighbourhood Discovery Game (Joo Chiat)	Inspired by the classic board game and brought to life with HIDDEN’s signature storytelling, MONOPOLY: HIDDEN Singapore turns the city into an in-world adventure. Hit the streets with Mr. Monopoly and his cheeky companion, Void Deck Cat, as Singapore’s neighbourhoods become living MONOPOLY boards. Every corner hides a story. Discover hidden gems, uncover forgotten histories, and unlock surprise rewards in this first-of-its-kind experience.  A kaleidoscope of colours, flavours, and stories awaits in the Katong-Joo Chiat Edition of MONOPOLY: HIDDEN Singapore. Begin your journey by passing GO! at Kim Choo Kueh Chang, collect your Utility Bag with M$200 MONOPOLY Money to spend at curated local spots, and a limited-edition Chance Card souvenir that unlocks exclusive perks when revealed.  The first 10 Coffee Meets Bagel couples to book this event will receive 10% discount off their ticket purchases. Find out more in the Coffee Meets Bagel app and their social media platforms.\nGenres: heritag	CULTURE	111 EAST COAST ROAD, Singapore 428801	1.30584898967439	103.904453626826	2026-01-16 00:00:00	2026-07-11 00:00:00	https://www.sgculturepass.gov.sg/events/636727?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.637	2026-04-06 08:54:46.946	6	4	Marine Parade
310	W8SRT025	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.36	2027-04-03 03:00:21.36	https://www.sgculturepass.gov.sg/events/W8SRT025?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.36	2026-04-05 12:29:37.517	6	4	Bishan
312	Lite Abstractionandtextureworkshop2	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.369	2027-04-03 03:00:21.369	https://www.sgculturepass.gov.sg/events/lite_abstractionandtextureworkshop2?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.369	2026-04-05 12:29:37.517	6	4	Bishan
311	550938	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.365	2027-04-03 03:00:21.365	https://www.sgculturepass.gov.sg/events/550938?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.365	2026-04-05 12:29:37.518	6	4	Bishan
315	Coppelia0326	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.376	2027-04-03 03:00:21.376	https://www.sgculturepass.gov.sg/events/coppelia0326?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.377	2026-04-05 12:29:37.518	6	4	Bishan
316	Purity0126	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.378	2027-04-03 03:00:21.378	https://www.sgculturepass.gov.sg/events/purity0126?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.379	2026-04-05 12:29:37.519	6	4	Bishan
320	P2pgphtr4	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.387	2027-04-03 03:00:21.387	https://www.sgculturepass.gov.sg/events/p2pgphtr4?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.387	2026-04-05 12:29:37.519	6	4	Bishan
325	594452	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.4	2027-04-03 03:00:21.4	https://www.sgculturepass.gov.sg/events/594452?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.401	2026-04-05 12:29:37.52	6	4	Bishan
329	Lite Filmstroll01	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.409	2027-04-03 03:00:21.409	https://www.sgculturepass.gov.sg/events/lite_filmstroll01?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.409	2026-04-05 12:29:37.52	6	4	Bishan
313	290000	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.371	2027-04-03 03:00:21.371	https://www.sgculturepass.gov.sg/events/290000?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.371	2026-04-05 12:29:37.512	6	4	Bishan
309	Rachm1125	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.354	2027-04-03 03:00:21.354	https://www.sgculturepass.gov.sg/events/rachm1125?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.355	2026-04-05 12:29:37.52	6	4	Bishan
314	1CVDIF25	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.374	2027-04-03 03:00:21.374	https://www.sgculturepass.gov.sg/events/1CVDIF25?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.375	2026-04-05 12:29:37.512	6	4	Bishan
317	PMTDD925	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.38	2027-04-03 03:00:21.38	https://www.sgculturepass.gov.sg/events/PMTDD925?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.381	2026-04-05 12:29:37.512	6	4	Bishan
318	Web0326	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.382	2027-04-03 03:00:21.382	https://www.sgculturepass.gov.sg/events/web0326?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.383	2026-04-05 12:29:37.513	6	4	Bishan
319	189617	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.384	2027-04-03 03:00:21.384	https://www.sgculturepass.gov.sg/events/189617?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.385	2026-04-05 12:29:37.513	6	4	Bishan
322	Lite Voiceofagen25	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.394	2027-04-03 03:00:21.394	https://www.sgculturepass.gov.sg/events/lite_voiceofagen25?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.394	2026-04-05 12:29:37.514	6	4	Bishan
323	P5oyb9duw	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.395	2027-04-03 03:00:21.395	https://www.sgculturepass.gov.sg/events/p5oyb9duw?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.396	2026-04-05 12:29:37.514	6	4	Bishan
324	545104	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.398	2027-04-03 03:00:21.398	https://www.sgculturepass.gov.sg/events/545104?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.399	2026-04-05 12:29:37.515	6	4	Bishan
326	SOT2607 1a	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.402	2027-04-03 03:00:21.402	https://www.sgculturepass.gov.sg/events/SOT2607-1a?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.402	2026-04-05 12:29:37.515	6	4	Bishan
327	577742	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.404	2027-04-03 03:00:21.404	https://www.sgculturepass.gov.sg/events/577742?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.404	2026-04-05 12:29:37.515	6	4	Bishan
328	Namhwa0925	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.406	2027-04-03 03:00:21.406	https://www.sgculturepass.gov.sg/events/namhwa0925?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.406	2026-04-05 12:29:37.516	6	4	Bishan
321	Lite Otw2025graffitisketching	Imported from SG Culture Pass	CULTURE	Singapore	1.3521	103.8198	2026-04-03 03:00:21.391	2027-04-03 03:00:21.391	https://www.sgculturepass.gov.sg/events/lite_otw2025graffitisketching?lang=en	CANCELLED	GOVERNMENT_API	2026-04-03 03:00:21.391	2026-04-05 12:29:37.516	6	4	Bishan
763	Pokémon Brass Concert	A special free concert featuring NHK Symphony Orchestra’s brass musicians performing beloved Pokémon music alongside classical favourites.	CULTURE	DBS Foundation Outdoor Theatre at Esplanade	1.2898	103.8553	2026-04-28 19:15:00	2026-04-28 20:00:00	https://www.esplanade.com/whats-on/festivals-and-series/series/classics/pokemon-brass-concert	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.905	2026-04-06 12:02:15.563	6	8	Singapore River
757	Flight of the Soul: Ancient Echoes to Modern Dreams	The Tampines Meridian Junior College Choir presents a musical journey spanning centuries of choral tradition, including music from the Renaissance and Romantic eras.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-25 17:45:00	2026-04-25 18:15:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/flight-of-the-soul-ancient-echoes-to-modern-dreams	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.864	2026-04-06 12:02:15.557	6	8	Singapore River
114	Mother's Day Concert 2026: Encounter II - Liang Wern Fook's Composition Showcase	Another Encounter with Liang Wern Fook Encounter II is the re-stage of the wildly successful Encounter concert in 2024, a rendition in pure Chinese orchestral version. The musical works and words of Cultural Medallion recipient Liang Wern Fook are an important part of common memories shared by Singaporeans growing up in the 80s and 90s. It is also a part of the Singapore Story. In his music, we encounter life and youth; we encounter uncertainty, home, and reconciliation; we also encounter ourselves. May we have new encounters at this Mother's Day concert!\nGenres: music, family-friendly, senior-friendly\nCategory: General\nLanguage: English, Mandarin\nPrice: From $19	CULTURE	FORMER SINGAPORE CONFERENCE HALL AND TRADE UNION HOUSE, 7 SHENTON WAY, Singapore 068810	1.27601990655194	103.848835345266	2026-05-08 00:00:00	2026-05-09 00:00:00	https://www.sgculturepass.gov.sg/events/lwf0526?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.424	2026-04-06 08:54:46.762	6	4	Downtown Core
758	Batidas Centro	Get up and groove to addictive samba beats! Join Batidas Centro as they share their love for Brazilian Percussion.	CULTURE	DBS Foundation Outdoor Theatre at Esplanade	1.2898	103.8553	2026-04-25 19:15:00	2026-04-25 19:45:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/batidas-centro	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.87	2026-04-06 12:02:15.557	6	8	Singapore River
189	Botanical Watercolour Painting For Beginners Workshop	Celebrate the diversity of Singapore tropical flora & fauna & appreciate the beauty of nature surrounding you through watercolour painting. Bring back an artcard that you will proudly call yours for yourself, friends or family! Be guided on the watercolour painting techniques of plants and flowers! All art materials are provided. Take yourself through an immersive art journey with understanding what makes Singapore the truly Garden City of the world!\nGenres: visualArts, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $56	CULTURE	KRETA AYER CONSERVATION AREA, 20 MOSQUE STREET, Singapore 059500	1.28369926134494	103.844615300363	2026-03-04 00:00:00	2026-06-04 00:00:00	https://www.sgculturepass.gov.sg/events/563022?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.541	2026-04-06 08:54:46.866	6	4	Singapore River
759	The Opera Asia Youth Showcase	The Opera Asia Youth Showcase brings outstanding opera singers from its acclaimed editions in Germany and Vienna to Singapore.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-26 18:45:00	2026-04-26 19:15:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/the-opera-asia-youth-showcase	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.877	2026-04-06 12:02:15.559	6	8	Singapore River
760	Squad Game	Witness this mesmerising showcase of precision, skill, and creativity through martial arts—wushu, kalaripayattu, and silat—from different cultures.	CULTURE	DBS Foundation Outdoor Theatre at Esplanade	1.2898	103.8553	2026-04-26 19:15:00	2026-04-26 19:45:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/squad-game	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.884	2026-04-06 12:02:15.56	6	8	Singapore River
761	Alouette Ensemble	Alouette Ensemble presents a genre-spanning repertoire from Studio Ghibli melodies to folk and classical pieces, inviting listeners to experience various musical styles.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-27 18:45:00	2026-04-27 19:15:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/alouette-ensemble	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.891	2026-04-06 12:02:15.561	6	8	Singapore River
762	Navigating Through Darkness	Percussive fingerstyle guitarist Jasper returns with Navigating Through Darkness—an emotional journey that demonstrates strength through resilience and empathy.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-28 18:45:00	2026-04-28 19:15:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/navigating-through-darkness	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.898	2026-04-06 12:02:15.562	6	8	Singapore River
206	Pluck & Pizz: The Musical	PLUCK & PIZZ is Singapore’s original harp musical — a magical family theatre experience where music quite literally becomes magic. Set in a fantastical world, the story follows Pluck, a graceful harp fairy from the joyful realm of Enchantia, who is called upon to restore harmony to the once-glorious kingdom of Cordavia. Bound by rigid traditions and ruled by the echoes of classical order, Cordavia has fallen into silence — and lost its soul.   At the edge of a dark forest, Pluck encounters Pizz, a fiery and free-spirited violinist whose jazz-like, improvisational music defies everything Cordavia stands for. Can they unite and awaken the spirit of a kingdom that forgot how to listen?   Created by Singapore’s pioneering harp school, Rave Harps, PLUCK & PIZZ continues a legacy of original harp musicals since 2012, including Pluck the Harp Fairy(2012), Pluck and the Magical Banyan Tree(2015), and Legends of the Harp (2019).   Pluck and Pizz is directed by award-winning harpist and educator	CULTURE	NATIONAL UNIVERSITY OF SINGAPORE, 50 KENT RIDGE CRESCENT, Singapore 119279	1.30272075606689	103.772897026742	2026-06-20 00:00:00	2026-06-21 00:00:00	https://www.sgculturepass.gov.sg/events/pizz0626?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.566	2026-04-06 08:54:46.887	6	4	Clementi
765	Roald Dahl's The BFG (School show)	Roald Dahl’s The BFG comes alive on stage in Singapore – a magical new production filled with big dreams and giant adventures.	CULTURE	Esplanade Theatre	1.2898	103.8553	2026-04-29 14:30:00	2026-04-29 16:20:00	https://www.esplanade.com/whats-on/2026/roald-dahls-the-bfg-school-show	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.92	2026-04-06 12:02:15.565	6	8	Singapore River
766	SP Vocal Talents	Feel every harmony and rhythm! SP Vocal Talents brings your favourite pop, musical, and dance-pop songs to life through a cappella arrangements.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-29 18:45:00	2026-04-29 19:15:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/sp-vocal-talents	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.927	2026-04-06 12:02:15.566	6	8	Singapore River
769	Sikh Kirtans	Through sacred ragas and poetic verse, Gurmat Sangeet Academy present musical offerings that speak of divine love.	CULTURE	DBS Foundation Outdoor Theatre at Esplanade	1.2898	103.8553	2026-04-30 19:45:00	2026-04-30 20:15:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/sikh-kirtans	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.946	2026-04-06 12:02:15.569	6	8	Singapore River
770	An Evening of Qawwali: At the Feet of the Beloved	Experience the ecstatic exaltations of Pakistani qawwali performed by Rizwan and Muazzam Ali Khan, inheritors of a 700- year-old Sufi lineage.	CULTURE	Esplanade Concert Hall (30 Apr), Esplanade Concourse (1 May)	1.2898	103.8553	2026-04-30 19:45:00	2026-04-30 21:45:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/an-evening-of-qawwali-at-the-feet-of-the-beloved	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.953	2026-04-06 12:02:15.57	6	8	Singapore River
773	Echoes of Guinea	Lose yourself in the vibrant rhythms of the West African djembe as it channels the cosmic energy that connects all of life’s moments.	CULTURE	Esplanade Courtyard (30 Apr), DBS Foundation Outdoor Theatre at Esplanade (3 May)	1.2898	103.8553	2026-04-30 20:30:00	2026-04-30 21:00:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/echoes-of-guinea	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.974	2026-04-06 12:02:15.572	6	8	Singapore River
771	Songs of Pilgrimage: the Llibre Vermell of Montserrat	Trace the echoes of 14th-century pilgrim voices to the mountain of Montserrat, where faith met festivity, and devotion found its rhythm.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-30 20:00:00	2026-04-30 20:45:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/songs-of-pilgrimage-the-llibre-vermell-of-montserrat	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.96	2026-04-06 12:02:15.571	6	8	Singapore River
772	Huayi Brewery	The second iteration of Huayi Brewery features works in progress by theatre practitioner Ric Liu and choreographer‑dancer Li Ruimin.	CULTURE	Esplanade Annexe Studio	1.2898	103.8553	2026-04-30 20:00:00	2026-04-30 21:20:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/huayi-chinese-festival-of-arts/events/huayi-brewery	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.967	2026-04-06 12:02:15.572	6	8	Singapore River
767	NHK Symphony Orchestra Special Concert	NHK Symphony returns after 24 years, featuring acclaimed pianist Kyohei Sorita in his Singapore debut.	CULTURE	Esplanade Concert Hall	1.2898	103.8553	2026-04-29 19:30:00	2026-04-29 21:30:00	https://www.esplanade.com/whats-on/festivals-and-series/series/classics/nhk-symphony-orchestra-special-concert	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.934	2026-04-06 12:02:15.567	6	8	Singapore River
764	Catch ‘Em Beats Carnival	High-energy family fun with games, creative activities, photo booth keepsakes, complimentary treats and unforgettable moments for all ages.	CULTURE	Esplanade Courtyard	1.2898	103.8553	2026-04-28 17:30:00	2026-04-28 21:00:00	https://www.esplanade.com/whats-on/2026/catch-em-beats-carnival	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.913	2026-04-06 12:02:15.564	6	8	Singapore River
768	Festival Opening: Dance of the Spirit Protector	Bask in the frenetic energy of the Kumpo as it radiates blessings and leaps with joy, marking the opening of the festival.	CULTURE	Esplanade Courtyard	1.2898	103.8553	2026-04-30 19:15:00	2026-04-30 19:45:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/festival-opening-dance-of-the-spirit-protector	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.939	2026-04-06 12:02:15.568	6	8	Singapore River
87	This Is Home - Guitar & Cajon Playing For Beginners @ One Commonwealth	This is Home is a 90-minute beginner-friendly workshop that invites participants to celebrate Singapore’s spirit through the beloved National Day song “Home” by Kit Chan. Using guitar and cajón, participants will learn simple chords and rhythms before coming together in an uplifting group jam. Blending music-making with a short reflection on Singapore’s history, the session fosters joy, unity, and national pride. All instruments are provided, making it accessible to youths, seniors, and underserved communities alike.  Accessibility options: Wheelchair accessible\nGenres: heritage, music, family-friendly, senior-friendly, accessibility-friendly\nCategory: TBA\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $100	CULTURE	CONSULATE OF THE REPUBLIC OF BENIN, 1 COMMONWEALTH LANE, Singapore 149544	1.30475068275648	103.796389550292	2026-02-22 00:00:00	2026-04-30 00:00:00	https://www.sgculturepass.gov.sg/events/lite_believermusicguitarcajon0605feb2026?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.383	2026-04-06 08:54:46.729	6	4	Queenstown
78	Sauce Appreciation Workshop	Where you will learn how to appreciate sauces Awesome Knowledge and Skills you will Learn in this Program Identify what is Umami taste and the 5 tastes ​Uncover the Secrets of making traditional artisanal soy sauce​ Find out about the history of Nanyang Sauce ​Have a taste of 5 of Nanyang Sauce's artisanal sauces​ Discover the BIG difference between commercially produced soy sauce versus traditional handmade soy sauce ​Learn techniques how to identify naturally fermented soy sauce2 Hours LIVE Session with our 3rd Generation Sauce Master + Learn how to appreciate sauces in a small class size +Sauce Discovery Tour + 1 set of 2 bottles of Mobile Nanyang Sauce Keychain retailing at $10\nGenres: heritage, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $69	CULTURE	18 CHIN BEE AVENUE, Singapore 619940	1.33323212657385	103.71110897496	2025-09-06 00:00:00	2026-06-28 00:00:00	https://www.sgculturepass.gov.sg/events/lite_sauceappreciationworkshop02?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.37	2026-04-06 08:54:46.907	6	4	Boon Lay
56	Makan Malam: A Supper Tour of Kampong Gelam	Name of event: Makan Malam: A Supper Tour of Kampong Gelam  Date: Saturday, 25 April 2026 Time: 10:00 - 11:30pm (approximately 90 mins) Venue: Sultan Gate Entrance, Malay Heritage Centre Price: $50 per person (Culture Pass eligible)   Join the OG foodies, nOm, in Kampong Gelam for a supper tour! Visit four Halal late-night spots, from heritage-legacy joints to modern flavours, and hear the stories behind 100-year-old murtabak, iconic teh tarik, curated cups of kopi, and Middle Eastern delicacies. Experience live demonstrations and insights from the hands that bring you these delectable dishes and drinks.\nGenres: heritage, couple-friendly\nCategory: General\nLanguage: English\nPrice: From $50	CULTURE	ISTANA KAMPONG GLAM, 85 SULTAN GATE, Singapore 198501	1.30238549657531	103.859901864649	2026-04-25 00:00:00	2026-04-25 00:00:00	https://www.sgculturepass.gov.sg/events/9401409110237?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.339	2026-04-06 08:54:46.694	6	4	Rochor
216	Traditional Lantern Craft: Paper Strapping Heritage	Discover Singapore’s heritage through a 1.5-hour lantern-making workshop. Once a common sight during Mid-Autumn Festival and temple events, handmade lanterns reflect a craft rooted in community life. Learn the traditional paper strapping method, personally passed down to our instructors by veteran craftsman Mr Yeo Swee Huat, who has dedicated his life to preserving this fading artform  Guided step by step, you’ll craft your own lantern while exploring the cultural symbolism and history behind it. With all materials provided, this hands-on workshop is perfect for families, friends, and all ages.  Note: The workshop will be conducted either at Arts Resource Hub @ 42 Waterloo Street or a classroom at Waterloo Centre. Both locations are located within 3 mins walk from Bras Basah MRT Station Exit E and 5 mins walk from Bencoolen MRT Station Exit B. Participants will receive an email with the exact location at least three days before the workshop.\nGenres: heritage\nCategory: General\nLanguage:	CULTURE	42 WATERLOO STREET, Singapore 187951	1.29839675246549	103.850923236615	2026-01-16 00:00:00	2026-06-27 00:00:00	https://www.sgculturepass.gov.sg/events/593214?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.58	2026-04-06 08:54:46.898	6	4	Museum
71	TPCC Presents: Tintinnabuli!	Tintinnabuli! presents a meditative journey through the sacred choral works of Estonian composer Arvo Pärt, whose distinctive tintinnabuli style—named for the Latin word for “bells”—weaves silence and sound into a radiant simplicity. From the serene supplication of Da Pacem Domine and the intimate devotion of The Woman with the Alabaster Box to the crystalline symmetry of Magnificat, Tintinnabuli! invites listeners into Pärt’s contemplative soundscape—a space of purity, stillness, and luminous spiritual resonance.  Accessibility options: Wheelchair accessible\nGenres: music, family-friendly, senior-friendly, accessibility-friendly\nCategory: TBA\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $30	CULTURE	FORMER PARLIAMENT HOUSE AND ANNEX BUILDING, 1 OLD PARLIAMENT LANE, Singapore 179429	1.28868822638874	103.851117733194	2026-04-24 00:00:00	2026-04-26 00:00:00	https://www.sgculturepass.gov.sg/events/tintinnabuli0426?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.36	2026-04-06 08:54:46.714	6	4	Singapore River
109	Ascent to the Bamboo Forest — A Dance Travelogue	Ascent to the Bamboo Forest — A Dance Travelogue serves as a rare window into a hidden geography of Asia: the mystical highlands of Northern Vietnam. Following a 2025 performance-lecture, Arts Fission dancers Aisha Lozano, Marveen Lozano, Andine Elaina, and Ignatius Sim have since distilled their initial movement vocabulary into a triptych under the guidance of Angela Liong. The work is a deeply personal contemplation of the reverence for the land, the sincerity of communal rituals, and the Traditional Ecological Knowledge gleaned from their time among the mountain villagers.  In a departure from traditional scoring, composer Chua Jon-Lin facilitates a kinetic soundscape where the dancers are also musicians. Utilizing bamboo culms, leaves, and organic materials, the dancers generate a live, rhythmic score that breathes with the movement.  Step into this transformed clearing and witness a quiet beauty—a way of life and an ancestral wisdom standing on the brink of imminent loss.  Accessi	CULTURE	FORMER PARLIAMENT HOUSE AND ANNEX BUILDING, 1 OLD PARLIAMENT LANE, Singapore 179429	1.28868822638874	103.851117733194	2026-05-05 00:00:00	2026-05-06 00:00:00	https://www.sgculturepass.gov.sg/events/ASCENTBF?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.415	2026-04-06 08:54:46.756	6	4	Singapore River
244	UV Resin Mahjong Making Workshop	This hands-on UV Resin Mahjong Charms Making Workshop invites you to create your own adorable, mahjong tile charms—perfect as keychains, bag tags, or meaningful gifts. Designed for beginners and craft enthusiasts alike, this workshop blends the fun of resin art with the rich symbolism of mahjong, a beloved game deeply rooted in Asian culture.\nGenres: heritage, visualArts, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $60	CULTURE	195 PEARL'S HILL TERRACE, Singapore 168976	1.28401889471841	103.841554531024	2025-09-04 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/pksqfqcjq?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.621	2026-04-06 08:54:46.933	6	4	Outram
774	Ritual Noh of Kurokawa – Shojo	Savour the refined artistry of Kurokawa noh as ritual theatre brings to life the myth of the sake sprite and the wine-seller.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-30 22:15:00	2026-04-30 23:30:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/ritual-noh-of-kurokawa-shojo	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.981	2026-04-06 12:02:15.573	6	8	Singapore River
775	Talk: Unveiling Heritage – The Timeless Art of Carpet Weaving in the Subcontinent	Encounter the intricate world of carpet weaving in the Indian subcontinent through a captivating lecture that interlaces history, artistry, and faith.	CULTURE	Esplanade Concert Hall Main Foyer	1.2898	103.8553	2026-05-01 14:00:00	2026-05-01 15:30:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/talk-unveiling-heritage-the-timeless-art-of-carpet-weaving-in-the-subcontinent	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.989	2026-04-06 12:02:15.574	6	8	Singapore River
776	Exchange: Cantu in Paghjella meets Peroveta	Corsican polyphonic hymns meet Papuan choral tides in this side-by-side demonstration—an engaging learning experience of two distinct island traditions.	CULTURE	Esplanade Recital Studio	1.2898	103.8553	2026-05-01 15:00:00	2026-05-01 16:00:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/exchange-cantu-in-paghjella-meets-peroveta	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.997	2026-04-06 12:02:15.575	6	8	Singapore River
780	Talk: The Legacy of Nusrat Fateh Ali Khan	Nusrat’s longtime manager Rashid Din shares rare insights into the qawwali icon’s lifelong pursuit of the divine through song.	CULTURE	Esplanade Recital Studio	1.2898	103.8553	2026-05-01 17:00:00	2026-05-01 18:00:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/talk-the-legacy-of-nusrat-fateh-ali-khan	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.023	2026-04-06 12:02:15.579	6	8	Singapore River
872	Singapore Quest: Uncover the City’s Secrets!	An Interactive Gamified Tour by Indulge Me Location: Singapore (various iconic and hidden spots) Date: Ongoing | Start anytime via th	CULTURE	10 Bayfront Avenue, Singapore, 018956, Singapore	1.28239713771706	103.85840539166	2026-04-05 11:00:00	2026-04-05 14:00:00	https://www.eventbrite.com.br/e/singapore-quest-uncover-the-citys-secrets-tickets-1970675469378	CANCELLED	GOVERNMENT_API	2026-04-05 14:17:54.689	2026-04-06 06:54:10.873	6	5	Downtown Core
875	THE INTIMACY RESET Private Workshop (For Couples) by Hedonist	REKINDLE YOUR DESIRE Reconnect emotionally and reignite your physical and sexual chemistry. Guided by our certified Intimacy Coach.	CULTURE	118 Joo Chiat Road, #01-01, Singapore, 427407, Singapore	1.3138416337121	103.899026144702	2025-03-05 02:00:00	2026-12-31 13:00:00	https://www.eventbrite.sg/e/the-intimacy-reset-private-workshop-for-couples-by-hedonist-tickets-1260488247279?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-05 14:17:54.761	2026-04-06 06:54:10.877	6	5	Paya Lebar
874	Singapore Quest: Uncover the City’s Secrets!	An Interactive Gamified Tour by Indulge Me Location: Singapore (various iconic and hidden spots) Date: Ongoing | Start anytime via th	CULTURE	10 Bayfront Avenue, Singapore, 018956, Singapore	1.28239713771706	103.85840539166	2025-05-16 17:30:00	2026-09-04 14:00:00	https://www.eventbrite.com.br/e/singapore-quest-uncover-the-citys-secrets-tickets-1352904075509?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-05 14:17:54.758	2026-04-06 06:54:10.878	6	5	Downtown Core
782	Mythology in Song: Legends of the Meitei People	The Laihui Ensemble brings to life the Meitei’s shamanic melodies and dances, echoing the region’s mythological lore and ceremonial devotion.	CULTURE	DBS Foundation Outdoor Theatre at Esplanade (1 May), Esplanade Concourse (2 May)	1.2898	103.8553	2026-05-01 20:00:00	2026-05-01 20:30:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/mythology-in-song-legends-of-the-meitei-people	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.039	2026-04-06 12:02:15.581	6	8	Singapore River
784	Ritual Noh of Kurokawa – Hagoromo	Take in the otherworldly beauty of Kurokawa noh as a centuries-old tale of a heavenly maiden and a fisherman is enacted.	CULTURE	Esplanade Concert Hall	1.2898	103.8553	2026-05-01 20:45:00	2026-05-01 21:45:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/ritual-noh-of-kurokawa-hagoromo	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.053	2026-04-06 12:02:15.582	6	8	Singapore River
778	Talk: Introduction to Kurokawa Noh	Unravel the world of gods, myths, and rural life. Explore the history and practices embedded in Yamagata’s winter ritual, Kurokawa noh.	CULTURE	Esplanade Black Room	1.2898	103.8553	2026-05-01 16:00:00	2026-05-01 17:00:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/talk-introduction-to-kurokawa-noh	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.011	2026-04-06 12:02:15.577	6	8	Singapore River
781	Kumpo: Spirit Protector and other Masquerade Dances	Witness the frenetic masquerade dance of the Kumpo, the Gambian spiritual guardian garbed in a heavy coat of dried palm leaves.	CULTURE	Esplanade Forecourt Garden	1.2898	103.8553	2026-05-01 19:00:00	2026-05-01 19:40:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/kumpo-spirit-protector-and-other-masquerade-dances	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.032	2026-04-06 12:02:15.58	6	8	Singapore River
785	Together	Gor Gor and Mei Mei's boredom sparks imaginative play, turning their home into a gateway to magical adventures.	CULTURE	Esplanade Theatre Studio	1.2898	103.8553	2026-05-02 11:00:00	2026-05-02 11:45:00	https://www.esplanade.com/whats-on/festivals-and-series/series/playtime/together	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.059	2026-04-06 12:02:15.583	6	8	Singapore River
873	THE INTIMACY RESET Private Workshop (For Couples) by Hedonist	118 Joo Chiat Road	CULTURE	Online	1.3521	103.8198	2026-04-05 00:00:00	2027-04-05 14:17:54.695	https://www.eventbrite.sg/e/the-intimacy-reset-private-workshop-for-couples-by-hedonist-tickets-1962953126643	CANCELLED	GOVERNMENT_API	2026-04-05 14:17:54.696	2026-04-06 06:54:10.871	6	5	Bishan
777	The Art of Chant: Voices of the Vedas	Bask in the soothing vibrations of Vedic hymns in a session of chants led by the Sathya Sai Centre for Educare.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-05-01 16:00:00	2026-05-01 16:30:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/the-art-of-chant-voices-of-the-vedas	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.005	2026-04-06 12:02:15.576	6	8	Singapore River
779	Community Canteen	Partake in Community Canteen, where food from temple, gurdwara, and monastery is shared with all in openness and generosity.	CULTURE	Esplanade Concert Hall Main Foyer	1.2898	103.8553	2026-05-01 16:30:00	2026-05-01 17:30:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/community-canteen	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.017	2026-04-06 12:02:15.578	6	8	Singapore River
783	Mor Lam Phii Fa: Ceremonies of the Spirit Healers	Dance to the ceremonial sounds of Isaan spirit healers, whose songs invoke ancestral power to cast out illness.	CULTURE	Esplanade Courtyard	1.2898	103.8553	2026-05-01 20:45:00	2026-05-01 21:30:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/mor-lam-phii-fa-ceremonies-of-the-spirit-healers	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.046	2026-04-06 12:02:15.582	6	8	Singapore River
786	Pipe Organ Tour	See the mighty Klais organ up close in this exclusive backstage tour revealing its towering pipes, intricate mechanisms, and captivating sounds.	CULTURE	Esplanade Concert Hall (Meeting Point: Concert Hall entrance, 15mins before start time.)	1.2898	103.8553	2026-05-02 13:30:00	2026-05-02 14:00:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/pipe-organ-tour	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.067	2026-04-06 12:02:15.584	6	8	Singapore River
845	Qanvast Hangout: Meet Interior Designers For Your Renovation	Renovating in 6 months? Chat with multiple reliable interior firms at the Qanvast Hangout! Save time and showroom hopping.	CULTURE	176 Orchard Rd #05-05, Singapore, 238843, Singapore	1.3024571584343	103.839857967124	2026-04-18 03:00:00	2026-04-26 11:30:00	https://www.eventbrite.sg/e/qanvast-hangout-meet-interior-designers-for-your-renovation-tickets-1986296347846?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-05 03:38:55.835	2026-04-05 12:34:33.139	6	5	Orchard
12	Constellations	Constellations by Nick Payne  Presented by The Winter Players  Co-Directed by Marwyn Ho and Michaela Leong  One relationship. Infinite possibilities. In how many universes can a beekeeper and a physicist fall in love?  Nick Payne’s Olivier award winning Constellations races through an intimately vast multiverse of a romance between an unlikely couple.  Parallel universes play out in a kaleidoscope of moments where every pause, word, or decision made can shift the course of their lives. Constellations uncovers the fragility of love, but also how it unfolds and endures through time and space.  Since its premiere in 2012 at London’s Royal Court Theatre, Constellations has taken the world by storm. Across the West End and Broadway, it has earned great international acclaim for its ingenious, inventive structure and deeply human heart.  Following their sold out production of Much Ado About Nothing, join The Winter Players as they begin their 2026 season with this modern classic of quantum p	CULTURE	SINGAPORE REPERTORY THEATRE, 20 MERBAU ROAD, Singapore 239035	1.29139762848398	103.841713459978	2026-04-02 00:00:00	2026-04-05 00:00:00	https://www.sgculturepass.gov.sg/events/CONSTELL?lang=en	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.274	2026-04-06 06:51:25.752	6	4	Singapore River
121	A Whole New World: A Heritage Walk Around City Square Mall	This official City Square Mall heritage tour brings visitors through the historic grounds of the former New World Amusement Park. Commissioned by City Square Mall and conducted by Hidden Heritage, the experience reveals how the district evolved from Singapore’s entertainment playground into the family-friendly destination it is today.      Step into the streets around City Square Mall and uncover the forgotten nightlife that once defined this district. Before cinemas and shopping centres, crowds gathered here for music, spectacle and late-night excitement at the legendary New World Amusement Park. This walk retraces the footprint of the former park and reveals how entertainment shaped everyday social life, from working families and sailors to performers and cabaret patrons.\nGenres: heritage, family-friendly\nCategory: General\nLanguage: English\nPrice: From $25	CULTURE	CITY SQUARE MALL, 180 KITCHENER ROAD, Singapore 208539	1.31142103107683	103.856624019991	2026-03-29 00:00:00	2026-05-10 00:00:00	https://www.sgculturepass.gov.sg/events/320880?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.437	2026-04-06 08:54:46.77	6	4	Rochor
182	Roots & Flavours: A Pulau Ubin Discovery	Embark on an adventure to Pulau Ubin. Meet at Changi Point Ferry Terminal and take a short bumboat ride to the island. Once on the island, hop onto the Ubin Van or take a stroll to Chek Jawa, a unique wetland conservation area teeming with diverse wildlife. Learn about the island history as we visit the House of the Late Village Head, the Tua Pek Kong Temple and the Wayang Stage. Lastly, we will have a taste of the island's food heritage by having lunch at one of the last few eateries left on the island before catching the ferry back to the mainland.\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $100	CULTURE	CHANGI POINT FERRY TERMINAL CHECKPOINT, 51 LORONG BEKUKONG, Singapore 499172	1.39087550591091	103.987577397649	2025-09-01 00:00:00	2026-05-31 00:00:00	https://www.sgculturepass.gov.sg/events/451542?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.53	2026-04-06 08:54:46.858	6	4	Changi
281	Singapore River Half-Day History Tour	Discover the Singapore River beyond its scenic beauty on a guided walking tour led by licensed local experts. Trace the dramatic transformation of a struggling port city into modern Singapore as stories of immigrants, colonial officers, and early leaders come to life. Walk through history and experience the hopes, struggles, and ambitions that shaped the nation and its iconic skyline\nGenres: heritage, family-friendly, senior-friendly, couple-friendly\nCategory: General\nLanguage: English\nPrice: From $40	CULTURE	SIX BATTERY ROAD, 6 BATTERY ROAD, Singapore 049909	1.28546633858293	103.851764064473	2026-03-20 00:00:00	2026-09-13 00:00:00	https://www.sgculturepass.gov.sg/events/651631?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.676	2026-04-06 08:54:46.973	6	4	Singapore River
515	Gabriel Hoe Solo Piano Concert	Experience how gabrielhoemusic came to be, from within. Gabriel Hoe presents his first solo concert, featuring music that has shaped his career and the relationships that supported him to be who he is today.  Joined by seven guest artists who embody meaningful chapters of his journey, these shared moments reveal how it has transformed and deepened his music over time.  A life journey told through collaborations, inviting audiences to encounter not just the pianist, but the person behind the piano and the community that makes the music possible.  Accessibility options: Wheelchair accessible, Calm spaces\nGenres: music, family-friendly, senior-friendly, accessibility-friendly, couple-friendly\nCategory: General\nLanguage: English\nAccessibility: Wheelchair accessible, Calm spaces\nPrice: From $55	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-05-16 00:00:00	2026-05-16 00:00:00	https://www.sgculturepass.gov.sg/events/gabriel0526?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-03 03:00:21.921	2026-04-06 08:54:46.78	6	4	Singapore River
30	Esplanade Presents Limelight 2026 St. Andrew’s School (Secondary) Concert Band	Highlighting the expressive range and storytelling power of the concert band, the programme brings together a cornerstone repertoire with contemporary colour, solo virtuosity, light-hearted charm, and cinematic favourites.   Holst’s Second Suite in F represents the foundations of the concert band tradition with its timeless folk melodies and brilliant writing. Bert Appermont’s Noah’s Ark adds rich modern textures and vivid, cinematic storytelling, while Gary Kuo’s Wingspan places the horn in the spotlight with a lyrical, soaring solo. Shifting from soaring lyricism to light-hearted delight, Leroy Anderson’s Clarinet Candy brings sparkle, wit, and playful energy to the stage.   Music from the screen completes the programme, with the atmospheric beauty of Joe Hisaishi’s Princess Mononoke and the bold, adventurous themes from John Powell’s How to Train Your Dragon, rounding off a concert that celebrates the versatility and colour of the concert band.   Bringing the arts to communities in 	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-04-14 00:00:00	2026-04-14 00:00:00	https://www.sgculturepass.gov.sg/events/donasas0426?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.301	2026-04-06 08:54:46.652	6	4	Singapore River
129	From Singapore to Syonan-To	This is a 5-hour heritage tour exploring Singapore's World War II history at two key sites. Participants visit Reflections at Bukit Chandu to learn about the 1942 battle between Japanese forces and the Malay Regiment, followed by the Former Ford Factory where the British surrender occurred.  Licensed STB guides lead both segments, providing historical context about these pivotal wartime events that shaped Singapore's heritage. The programme includes coach transfers and lunch between locations.\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $100	CULTURE	REFLECTION AT BUKIT CHANDU (OPIUM HILL), 31K PEPYS ROAD, Singapore 118458	1.27948288384042	103.794229897693	2026-05-16 00:00:00	2026-05-16 00:00:00	https://www.sgculturepass.gov.sg/events/303261?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.451	2026-04-06 08:54:46.778	6	4	Queenstown
53	Lepak Live: Beraya Benor	Following sold out runs of Was-Wasan 2020, Beria Beraya, Sesak Senak Semput, Habis Habisan and Terbaik Di Temasek, Beraya Benor is a celebration of Aidilfitri in the craziest manner possible.  Be prepared for a night of raucous laughter, jaw dropping spectacle and heartfelt tributes. Join Hafidz Rahman and Zuhairi Idris as they bring you through the best of Hari Raya entertainment; like none other.  Accessibility options: Wheelchair accessible\nGenres: theatre, accessibility-friendly\nCategory: PG13\nLanguage: Malay\nAccessibility: Wheelchair accessible\nPrice: From $78	CULTURE	HOME TEAM SCIENCE AND TECHNOLOGY AGENCY (HTX), 1 STARS AVENUE, Singapore 138507	1.29590891610673	103.792311644301	2026-04-23 00:00:00	2026-04-24 00:00:00	https://www.sgculturepass.gov.sg/events/BERAYA26?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.334	2026-04-06 08:54:46.688	6	4	Queenstown
117	Hand Cloth Puppets Making: Crafting Characters, Telling Heritage	Hand Cloth Puppets Making is a 1.5 hours hands-on workshop that introduces participants to the cultural roots of hand cloth puppetry. Traditionally used in folk storytelling, temple festivities and community gatherings, these puppets played an important role in early Singapore as tools for entertainment, education and passing down values and legends.  Participants will learn about the history and symbolism of hand cloth puppets before crafting their own characters using cloth and simple materials. Through guided making and storytelling, the workshop highlights how puppetry connects visual art with oral heritage across generations.  Brought to you by Trendsen Cultural Enterprise. Use your $100 SG Culture Pass credits for this workshop.  Note: The workshop will be conducted either at Arts Resource Hub @ 42 Waterloo Street or a classroom at Waterloo Centre. Both locations are located within 3 mins walk from Bras Basah MRT Station Exit E and 5 mins walk from Bencoolen MRT Station Exit B. P	CULTURE	42 WATERLOO STREET, Singapore 187951	1.29839675246549	103.850923236615	2026-03-08 00:00:00	2026-05-09 00:00:00	https://www.sgculturepass.gov.sg/events/633372?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.431	2026-04-06 08:54:46.766	6	4	Museum
818	FRDG Lecture: Design Strategies	A webinar on design strategies in 6 key areas—from morphology to stewardship—for building resilient, low-carbon multi-unit housing.	CULTURE	Online	1.3521	103.8198	2026-04-21 16:00:00	2026-04-21 17:00:00	https://www.eventbrite.ca/e/frdg-lecture-design-strategies-tickets-1980100827879	CANCELLED	GOVERNMENT_API	2026-04-05 01:46:01.114	2026-04-05 15:03:01.275	6	5	Bishan
589	Delicious Hunger: Walk with Hai Fan	This Earth Day, join Ethos Books for a morning walk along Wallace Trail, exploring Singapore’s biodiversity through the eyes of Hai Fan, author of award-winning short story collection, Delicious Hunger.  This easy walk spotlights Alfred Russel Wallace’s work in Singapore and introduces some of the forest’s distinctive local flora. Along the way, you’ll get a glimpse of what foraging in the rainforest might have looked like, and leave with a deeper appreciation of its hidden ecosystems and layered cultural histories. The walk will also feature short readings by Hai Fan from his book, Delicious Hunger.  The walk will be conducted in Mandarin and English, with Hai Fan introducing each segment in Mandarin, accompanied by an English interpreter. Each participant who has purchased Hai Fan's book can have it signed by Hai Fan during the last 30 minutes of the programme.  Meeting point: Hillview MRT Exit A  About your guide: Hai Fan is the pen name of Ang Tiam Huat, a Singaporean writer who en	CULTURE	HILLVIEW MRT STATION, 510 UPPER BUKIT TIMAH ROAD, Singapore 678211	1.36288845715168	103.767780907707	2026-04-25 00:00:00	2026-04-25 00:00:00	https://www.sgculturepass.gov.sg/events/lite_delicioushunger2026?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-04 07:10:32.681	2026-04-06 08:54:46.691	6	4	Bukit Panjang
339	Discover Henna	Discover Henna” is a 90-minute introductory workshop that invites participants to experience the beauty and meaning of henna from both cultural and creative perspectives. Through storytelling, live demonstration, and guided drawing practice, participants will gain a foundational understanding of henna’s history, symbolism, and techniques. The session ends with a hands-on opportunity to create a basic henna design on the skin or a take-home card using natural henna or henna-style tools. Perfect for first-timers, the curious, or anyone looking to explore henna as both a traditional artform and a personal creative outlet.\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $38	CULTURE	970 GEYLANG ROAD, Singapore 423492	1.31574854825643	103.897424591098	2025-09-28 00:00:00	2026-04-25 00:00:00	https://www.sgculturepass.gov.sg/events/564325?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-03 03:00:21.436	2026-04-06 08:54:46.707	6	4	Paya Lebar
736	Tepuk-Tepuk Raya	Celebrate Hari Raya with a vibrant dikir barat showcase featuring five tertiary groups in rhythmic harmony.	CULTURE	DBS Foundation Outdoor Theatre at Esplanade	1.2898	103.8553	2026-04-18 15:00:00	2026-04-18 15:45:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/tepuk-tepuk-raya	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.716	2026-04-06 12:02:15.535	6	8	Singapore River
738	Dua Wajah, Satu Suara	Isnina and Mai Dhaniyah unite for a festive Hari Raya performance, honouring timeless classics with heartfelt vocals, backed by a dynamic live band.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-18 19:30:00	2026-04-18 20:00:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/pesta-raya-malay-festival-of-arts/events/dua-wajah-satu-suara	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.729	2026-04-06 12:02:15.538	6	8	Singapore River
787	Workshop: Introduction to Corsican Polyphonic Singing	With Spartimu, learn the art of shared resonance in Corsican polyphony while exploring its heritage and intricate vocal techniques.	CULTURE	Esplanade Recital Studio	1.2898	103.8553	2026-05-02 15:00:00	2026-05-02 16:00:00	https://www.esplanade.com/whats-on/festivals-and-series/festivals/2026/a-tapestry-of-sacred-music/events/workshop-introduction-to-corsican-polyphonic-singing	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.074	2026-04-06 12:02:15.585	6	8	Singapore River
148	[AFCC 2026 Public Programme] The Magic of Tang Yuan from 'The Enchanted Orchard: A Taste of Home'	Step into an enchanted orchard where flowers glow, fruits whisper memories, and rice balls sparkle with colour.   Join author–illustrator Esther Siam for an interactive storytelling of The Enchanted Orchard: A Taste of Home. Children and families will journey with two sisters as they gather magical colours for Tang Yuan, then enjoy a playful hands-on activity: rolling colourful “rice balls” with clay or dough. Along the way, they will witness a butterfly pea flower colour-change demo, smell pandan leaves, and imagine their own flavours of home. This joyful programme celebrates family bonds, Asian traditions, and the wonder of nature through story.  Accessibility options: Wheelchair accessible\nGenres: literaryArts, family-friendly, accessibility-friendly\nCategory: General\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $25	CULTURE	CENTRAL PUBLIC LIBRARY, 100 VICTORIA STREET, Singapore 188064	1.29743229408405	103.854071363949	2026-05-23 00:00:00	2026-05-23 00:00:00	https://www.sgculturepass.gov.sg/events/AF26PPW2?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.481	2026-04-06 08:54:46.803	6	4	Museum
70	SNYS in Concert: Tchaikovsky Symphony No. 2	The Singapore National Youth Sinfonia and Associate Conductor Seow Yibin present a colourful programme of magic and myth, folklore and folktunes. Be swept up by the wild sorcery of a Night on Bald Mountain, before the SNYS unveils the magical ballet of Tchaikovsky’s Nutcracker. Take a trip to Sibelius’s Karelian landscape and end the evening with Tchaikovsky’s less-heard but no less instantly appealing Second Symphony.  FEATURING  Singapore National Youth Sinfonia / Seow Yibin, SNYO Associate Conductor   PROGRAMME  Mussorgsky Night on Bald Mountain (arr. Rimsky-Korsakov) Tchaikovsky Excerpts from The Nutcracker  Sibelius Karelia Overture Tchaikovsky Symphony No. 2 in C minor, Op. 17\nGenres: music\nCategory: General\nLanguage: English\nPrice: From $15	CULTURE	Singapore	1.3521	103.8198	2026-04-26 00:00:00	2026-04-26 00:00:00	https://www.sgculturepass.gov.sg/events/YSF2617-1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.359	2026-04-06 08:54:46.712	6	4	Bishan
92	Kueh Clay Accessories Workshop	Kueh Clay Accessories WorkshopTurn your favourite traditional treats into adorable, wearable art! In this beginner-friendly 2-hour workshop, you’ll learn how to craft miniature versions of iconic local kueh — from tutu kueh and ang ku kueh to png kueh.   Guided step by step, you’ll pick up simple clay techniques to shape, texture, and assemble your creations into accessories you can actually wear or gift.   What you’ll take home:  2–3 handmade accessories of your choice — choose from earrings, hair clips, necklaces, bracelets, brooch pins, or keychains — all designed by you! (Quantity is dependent on individual's pace)   Perfect for anyone who loves kueh, crafts, or just wants a fun hands-on experience to remember.   Drop us an email at sales@theassembly.space for other enquiries.\nGenres: heritage, visualArts\nCategory: TBA\nLanguage: English\nPrice: From $100	CULTURE	SONG LIN BUILDING, 1 SYED ALWI ROAD, Singapore 207628	1.30634552691514	103.858739925463	2025-12-05 00:00:00	2026-04-30 00:00:00	https://www.sgculturepass.gov.sg/events/lite_kuehclay1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.39	2026-04-06 08:54:46.735	6	4	Rochor
88	This Is Home - Guitar & Cajon Playing For Beginners @ Tampines Plaza 2	This is Home is a 90-minute beginner-friendly workshop that invites participants to celebrate Singapore’s spirit through the beloved National Day song “Home” by Kit Chan. Using guitar and cajón, participants will learn simple chords and rhythms before coming together in an uplifting group jam. Blending music-making with a short reflection on Singapore’s history, the session fosters joy, unity, and national pride. All instruments are provided, making it accessible to youths, seniors, and underserved communities alike.  Accessibility options: Wheelchair accessible\nGenres: heritage, music, family-friendly, senior-friendly, accessibility-friendly\nCategory: TBA\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $100	CULTURE	LEARNING KIDZ ACADEMY PTE. LTD., 5 TAMPINES CENTRAL 1, Singapore 529541	1.35316637447594	103.942688326666	2026-02-22 00:00:00	2026-04-30 00:00:00	https://www.sgculturepass.gov.sg/events/lite_believermusicguitarcajon0101afeb2026?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.384	2026-04-06 08:54:46.73	6	4	Tampines
102	Kisah Malam: Night-time Tales of Kampong Gelam	Name of event: Kisah Malam: Night-time Tales of Kampong Gelam Date: Saturday, 25 April 2026 & 2 May 2026 Time: 9:00 - 10:30pm (approximately 90 mins) Venue: Sultan Gate Entrance, Malay Heritage Centre Price: $50 per person (Culture Pass eligible)  Step into the heart of Kampong Gelam after dark. This guided walking tour uncovers the district’s rich heritage and hidden tales. Hear famous stories whispered for generations, alongside lesser-known accounts long kept secret… until now. This is more than just a tour. Through interactive segments and immersive storytelling, you’ll be drawn into the experience and become part of the narrative itself. Walk carefully, listen closely, and discover stories that refuse to stay buried.    The event is curated by Naqiah and Arshad from THS POV.  This tour is rated Advisory 16 and a valid ID is required to participate.\nGenres: heritage, couple-friendly\nCategory: Advisory 16\nLanguage: English\nPrice: From $50	CULTURE	ISTANA KAMPONG GLAM, 85 SULTAN GATE, Singapore 198501	1.30238549657531	103.859901864649	2026-04-25 00:00:00	2026-05-02 00:00:00	https://www.sgculturepass.gov.sg/events/9401544573149?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.405	2026-04-06 08:54:46.746	6	4	Rochor
89	This Is Home - Voice & Keyboard Playing For Beginners @ One Commonwealth	Voices & Keys is a 90-minute beginner-friendly workshop where participants discover the joy of music through keyboard and singing. Guided step by step, they will learn simple keyboard chords and vocal warm-up techniques, then combine both to perform Singapore’s iconic song “Home” by Kit Chan.Designed for all ages and backgrounds, the session nurtures confidence, self-expression, and collaboration in a supportive setting. With all instruments provided, participants will leave inspired by the shared experience of making music and celebrating national pride together.\nGenres: heritage, music\nCategory: TBA\nLanguage: English\nPrice: From $100	CULTURE	CONSULATE OF THE REPUBLIC OF BENIN, 1 COMMONWEALTH LANE, Singapore 149544	1.30475068275648	103.796389550292	2026-02-12 00:00:00	2026-04-30 00:00:00	https://www.sgculturepass.gov.sg/events/lite_believermusicvoiceandkeys0605jan2026?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.385	2026-04-06 08:54:46.732	6	4	Queenstown
107	BattleBox - Enhanced Experience (Audio Guide + Projection Rooms) - Local (Singaporean)	Located within the depths of Fort Canning Hill, the Battlebox is Singapore’s only World War II bunker that is still operational, albeit as a historic site, today. Built in 1936 and completed in 1939, the Battlebox served as the headquarters for the defending Allied forces against the invading Japanese army in the final days of the Malayan Campaign (8 Dec 1941 – 15 Feb 1942).\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $10	CULTURE	BATTLE BOX (FORMERLY FAR EAST COMMAND CENTRE), 2 COX TERRACE, Singapore 179622	1.29544345581775	103.846103299786	2026-02-04 00:00:00	2026-05-04 00:00:00	https://www.sgculturepass.gov.sg/events/317242?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.412	2026-04-06 08:54:46.753	6	4	Museum
694	What is Taste	Wu Mali’s project traces migration histories through food, using interviews and film. Centred on Cijin Island, it invites collective storytelling, workshops, and participatory exchange through cooking and memory.	CULTURE	Jendela (Visual Arts Space)	1.2898	103.8553	2026-04-06 23:59:59	2026-08-10 23:59:00	https://www.esplanade.com/whats-on/festivals-and-series/series/visual-arts/what-is-taste	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.42	2026-04-06 12:02:15.486	6	8	Singapore River
153	Batik Painting with Kamal Dollah	An Authentic Batik Experience! Discover the beauty of Batik—a cornerstone of Southeast Asian art and heritage—at Singapore’s dedicated batik-making facility. Step inside a genuine working studio where the craft is practiced in its truest form and find inspiration in the professional masterpieces on display. Guided by renowned artist Kamal Dollah, you will go beyond the basics to understand the soul of this craft. This 2.5-hour workshop offers a rare, hands-on opportunity to create your own color-fast, wearable artwork. Working within an environment designed specifically for the batik process, you are guaranteed an experience that is as educational as it is creative.\nGenres: heritage, visualArts, family-friendly, senior-friendly, couple-friendly\nCategory: TBA\nLanguage: English\nPrice: From $94	CULTURE	Singapore	1.3521	103.8198	2026-04-11 00:00:00	2026-05-23 00:00:00	https://www.sgculturepass.gov.sg/events/lite_batikpainting2026apr?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.488	2026-04-06 08:54:46.816	6	4	Bishan
608	Strengthening Parent-Youth Relationships: Managing Emotions	Join us online to learn how to connect better with your teen and handle those tricky emotions together!	CULTURE	Online	1.3521	103.8198	2026-04-09 12:00:00	2026-04-09 13:30:00	https://www.eventbrite.sg/e/strengthening-parent-youth-relationships-managing-emotions-tickets-1984112810828	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:18.666	2026-04-06 07:36:42.553	6	5	Bishan
695	山川人文 Mountains, Rivers, and Humanity	Embark on a breathtaking musical journey through China's majestic landscapes and rich cultural tapestry with MOJO Chinese Orchestra.	CULTURE	Esplanade Concert Hall	1.2898	103.8553	2026-04-05 06:00:00	2026-04-05 07:00:00	https://www.esplanade.com/whats-on/festivals-and-series/series/beautiful-sunday/mountains-rivers-and-humanity	CANCELLED	GOVERNMENT_API	2026-04-04 14:42:46.427	2026-04-06 06:54:14.931	6	8	Singapore River
130	Fun with Parent-Child Travel Journal 亲子旅游手帐	Fun with Parent-Child Travel Journal Workshop is designed for parents and children aged 7–12 to foster creativity, promote parent–child bonding, and inspire a love for the Chinese language. Through guided activities, participants will learn simple journal design and decoration techniques, and record travel memories using Chinese words, drawings, and creative layouts. The workshop provides a meaningful platform for families to engage in collaborative storytelling, strengthening both their connection to one another and to the language.\nGenres: literaryArts\nCategory: TBA\nLanguage: English\nPrice: From $75	CULTURE	BRAS BASAH POST OFFICE, 231 BAIN STREET, Singapore 180231	1.29668049288701	103.853719883339	2026-05-16 00:00:00	2026-05-16 00:00:00	https://www.sgculturepass.gov.sg/events/lite_journal260516?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.453	2026-04-06 08:54:46.779	6	4	Museum
131	SUPERSONIC: Women Who Changed Music	The International Festival Chorus of Singapore presents Supersonic, a tribute to women whose artistry has transformed music across cultures and centuries.  Supersonic weaves a vibrant global tapestry – blending protest anthems, introspective ballads, and contemporary voices from musical traditions worldwide.  Be it in defiance or in celebration, each piece spotlights women who've used music to challenge norms, uplift communities, and redefine traditions. Through our songs, we honor these women pioneers who broke barriers through courage and creativity.  Join IFC's diverse singers for an unforgettable journey celebrating these trailblazers – past, present, and future.  Accessibility options: Wheelchair accessible\nGenres: music, family-friendly, senior-friendly, accessibility-friendly\nCategory: General\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $35	CULTURE	NANYANG ACADEMY OF FINE ARTS (CAMPUS 1), 80 BENCOOLEN STREET, Singapore 189655	1.2994633317348	103.851185941153	2026-05-16 00:00:00	2026-05-16 00:00:00	https://www.sgculturepass.gov.sg/events/SONICIFC?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.454	2026-04-06 08:54:46.781	6	4	Museum
170	Sand Painting: Layering Colours, Preserving Traditions	Discover the beauty of sand painting in this 1.5 hours hands-on workshop inspired by Chinese and Asian decorative traditions. Participants will explore how layered coloured sand has been used in ornamental art, often displayed in bottles or jars as symbols of beauty and harmony.  Guided step by step, participants will learn techniques of layering, contouring and blending colours to create images inside jars or clear cases. The process encourages patience, creativity, and mindful expression.  Brought to you by Trendsen Cultural Enterprise. Use your $100 SG Culture Pass credits for this workshop.  Note: The workshop will be conducted either at Arts Resource Hub @ 42 Waterloo Street or a classroom at Waterloo Centre. Both locations are located within 3 mins walk from Bras Basah MRT Station Exit E and 5 mins walk from Bencoolen MRT Station Exit B. Participants will receive an email with the exact location at least three days before the workshop.  Accessibility Options: Wheelchair accessibl	CULTURE	42 WATERLOO STREET, Singapore 187951	1.29839675246549	103.850923236615	2026-02-27 00:00:00	2026-05-28 00:00:00	https://www.sgculturepass.gov.sg/events/634938?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.513	2026-04-06 08:54:46.838	6	4	Museum
696	SMU Chamber Choir	Experience the rich harmonies of SMU Chamber Choir in an uplifting choral showcase spanning classical, contemporary and pop favourites.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-05 07:00:00	2026-04-05 07:30:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/smu-chamber-choir	CANCELLED	GOVERNMENT_API	2026-04-04 14:42:46.435	2026-04-06 06:54:14.939	6	8	Singapore River
176	Makan Culture by Jo Tan (SG)	A community performance that ticks various nation-building boxes is disrupted by a critic, sparking off a lively debate about what elevates food and art. Through a communal sharing of local eats and spicy stories, the audience and performers come together to answer the question – What makes us worthy?  Be part of this riotous interactive experience featuring music, theatre and even puppetry, all which you can wash down with an actual Singapore dish as part of this food-inspired performance.  This programme is part of the Singapore International Festival of Arts (SIFA) 2026, organised by Arts House Group.\nGenres: theatre, music, dance\nCategory: 6 and Above\nLanguage: English\nPrice: From $16	CULTURE	VICTORIA CONCERT HALL, 11 EMPRESS PLACE, Singapore 179558	1.28833992689454	103.851652282501	2026-05-15 00:00:00	2026-05-30 00:00:00	https://www.sgculturepass.gov.sg/events/SIFA2608?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.522	2026-04-06 08:54:46.846	6	4	Singapore River
595	The Cycle of Grace 八雅之循 Cultural Extravaganza 华彩	Presented by The TENG Ensemble and Singapore Chinese Dance Theatre, “The Cycle of Grace” is a music and dance extravaganza inspired by the refined cultural pursuits of the Chinese literati, reimagined through sound, movement, and visual storytelling.  The cross-disciplinary production explores the ideas, values, and virtues associated with each of the Eight Graces, reinterpreted through contemporary artistic expressions, and reintroduces the graces in ways that highlight their enduring relevance in contemporary life.This performance is co-presented with The TENG Ensemble as part of Cultural Extravaganza 2026.   Please visit singaporen.sg/ce for more information.  Accessibility options: Wheelchair accessible, Relaxed performance\nGenres: music, dance, family-friendly, senior-friendly, accessibility-friendly, couple-friendly\nCategory: General\nLanguage: Mandarin\nAccessibility: Wheelchair accessible, Relaxed performance\nPrice: From $28	CULTURE	SINGAPORE CHINESE CULTURAL CENTRE, 1 STRAITS BOULEVARD, Singapore 018906	1.27582919242099	103.849576388626	2026-05-30 00:00:00	2026-05-31 00:00:00	https://www.sgculturepass.gov.sg/events/ce2026c?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-04 07:10:32.888	2026-04-06 08:54:46.847	6	4	Downtown Core
396	SLOMOSEXUAL: LIVE Standup Comedy Special feat. Nebulous Niang	NOTE: Venue is Blu Jaz CLARKE QUAY, not Blu Jaz Haji Lane.  Catch Nebulous Niang’s flagship hour-long SOLD-OUT standup comedy special, SLOMOSEXUAL! Fresh from the Edinburgh Fringe Festival (Hidden Gem - FringeReview.co.uk) and Saigon International Comedy Festival!  Once a “Happily” Married Chinese Woman with Kids, her real life only began after she summoned up the self-esteem to leave her miserable marriage, and at 33, used her freedom to finally fulfil her childhood dream of Lesbianing™. By the end of the show, you will be able to answer key questions such as: Do her daughters know she’s gay? Did she find True Love? Is she still Chinese? And most importantly, What took her so damn long?!!  Blu Jaz Restaurant and Bar opens at 6.30pm - come early for dinner and drinks! Show starts at 8pm Show ends at 9.45pm No intermission  Full Menu, Alcoholic and Non-Alcoholic drinks are available for purchase at the venue.\nGenres: theatre, music\nCategory: R18 and Above\nLanguage: English\nPrice: From $	CULTURE	NANYANG INSTITUTE OF MANAGEMENT, 6 EU TONG SEN STREET, Singapore 059817	1.2888737988701	103.846797382693	2026-05-06 00:00:00	2026-05-06 00:00:00	https://www.sgculturepass.gov.sg/events/SLOMO605?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-03 03:00:21.62	2026-04-06 08:54:46.755	6	4	Singapore River
110	Hans Graf Farewell Series: Scheherazade	In the first of his Farewell Concert Series as the Singapore Symphony Orchestra’s Quantedge Music Director, Hans Graf conducts Rimsky-Korsakov’s Scheherazade, transporting you into the magical world of One Thousand and One Nights. Let its titular heroine tell you of seafaring sagas, desert princes and the spiced festivals of Arabian legend, painted in five captivating canvases. Spanish violinist Leticia Moreno also joins the SSO in the intense, heady brilliance of the Second Violin Concerto by Polish composer Karol Szymanowski.   FEATURING Singapore Symphony Orchestra Hans Graf, Quantedge Music Director Leticia Moreno, violin*   PROGRAMME PROKOFIEV The Love for Three Oranges: March and Scherzo  SZYMANOWSKI Violin Concerto No. 2, Op. 61* RIMSKY-KORSAKOV Scheherazade, Op. 35   Accessibility Options: Wheelchair accessible\nGenres: music\nCategory: General\nLanguage: English\nPrice: From $15	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-05-07 00:00:00	2026-05-08 00:00:00	https://www.sgculturepass.gov.sg/events/SOT2619-1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.417	2026-04-06 08:54:46.757	6	4	Singapore River
859	Leather Crafting: Ketupat Pouch Workshop with Satay Pencil Cover	Jom belajar buat beg ketupat dan penutup pensel satay guna kraftangan kulit secara santai dan menyeronokkan!	CULTURE	46 Kim Yam Road, #02-11, Singapore, 239351, Singapore	1.3521	103.8198	2026-04-05 03:00:00	2026-04-05 10:00:00	https://www.eventbrite.com/e/leather-crafting-ketupat-pouch-workshop-with-satay-pencil-cover-tickets-1986628120186	CANCELLED	GOVERNMENT_API	2026-04-05 07:28:33.608	2026-04-05 12:29:37.572	6	5	Bishan
860	[APRIL PROMO] Aurora Revive — A Wellness + Rejuvenation Lab	Are you feeling constantly drained, low on energy, or struggling to keep up with the demands of daily life? You’re not alone.	CULTURE	140 Paya Lebar Road, #05-26, Singapore, 409015, Singapore	1.3521	103.8198	2026-04-05 03:00:00	2026-04-05 04:00:00	https://www.eventbrite.sg/e/april-promo-aurora-revive-a-wellness-rejuvenation-lab-tickets-1986396934704	CANCELLED	GOVERNMENT_API	2026-04-05 07:28:33.611	2026-04-05 12:29:37.572	6	5	Bishan
111	Fishy Business: Jurong Fishery Port Tour	Visiting Jurong Fishery Port on your own can be overwhelming, with heavy vehicles, shouting vendors, and a maze of activity. Join Hidden Heritage for a guided experience that gives you safe, exclusive access to the port’s inner workings. You’ll get an up-close look at how seafood is received, sorted, and sold, without the confusion.  Uncover the untold stories behind Singapore’s seafood trade, from humble merchants to large-scale distributors feeding the nation. Beyond just fish, this tour delves into history, tracing Singapore’s earliest fish markets.  Please refer to Terms and Conditions for Port Access, Meeting Point, Safety Measures & Things To bring, Wet Weather Plan & Late Arrivals, Booking And Payment, Age and Health Requirements, Photo And Video Usage, Liability\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $53	CULTURE	JURONG FISHERY PORT, 35 FISHERY PORT ROAD, Singapore 619742	1.3083363068711	103.724033117888	2025-10-03 00:00:00	2026-05-08 00:00:00	https://www.sgculturepass.gov.sg/events/278640?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.418	2026-04-06 08:54:46.758	6	4	Pioneer
200	Katong & Joo Chiat: Heritage of Peranakan Roots and Cultural Stories	Step into the vibrant streets of Katong and Joo Chiat, Singapore’s first designated Heritage Town, where Peranakan culture and multicultural traditions come alive. Explore colourful shophouses with ornate motifs, heritage landmarks such as the Joo Chiat Police Station and Angsana Tree, and nostalgic bakeries like Katong Bakery  A highlight of the tour includes visiting Kim Choo Kueh Chang, a third-generation family business. Through stories, architecture, and food heritage, participants will gain an authentic glimpse into the identity and legacy of this unique Peranakan enclave\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $48	CULTURE	JOO CHIAT COMMUNITY CLUB, 405 JOO CHIAT ROAD, Singapore 427633	1.30742001412626	103.904218435316	2026-01-25 00:00:00	2026-06-13 00:00:00	https://www.sgculturepass.gov.sg/events/595567?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.557	2026-04-06 08:54:46.88	6	4	Marine Parade
858	Otaket 2026: Jumpstart	Otaket 2026 is an ACG focused artist market, featuring artist booths, guest cosplayers, and ACG related activities.	CULTURE	1 Venture Avenue, Singapore, 608521, Singapore	1.33186505450509	103.744881694882	2026-04-11 03:00:00	2026-04-11 11:00:00	https://www.eventbrite.com/e/otaket-2026-jumpstart-tickets-1983777800804	CANCELLED	GOVERNMENT_API	2026-04-05 07:28:33.565	2026-04-06 09:34:55.742	6	5	Jurong East
698	CONNECTIONS	CONNECTIONS unites Republic Polytechnic dancers, blending urban, traditional, contemporary and martial forms into a vibrant celebration of diversity.	CULTURE	DBS Foundation Outdoor Theatre at Esplanade	1.2898	103.8553	2026-04-05 11:15:00	2026-04-05 11:45:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/connections	CANCELLED	GOVERNMENT_API	2026-04-04 14:42:46.448	2026-04-06 06:54:14.947	6	8	Singapore River
124	Traditional Book Binding & Cover Art: Stitching Stories Together	Step into the world of handcrafted books with Traditional Bookbinding & Cover Art, a 1.5 hours hands-on workshop rooted in heritage. Before modern printing, books were carefully stitched using traditional Chinese binding methods that reflected values of learning, preservation and storytelling.  Participants will explore the four-hole binding technique commonly used in early Chinese texts, then personalise their booklets through brush-painted cover art. This combination of craft and creativity offers insight into how such practices travelled with Chinese immigrants to Singapore and became part of local cultural life.  Brought to you by Trendsen Cultural Enterprise. Use your $100 SG Culture Pass credits for this workshop.  Note: The workshop will be conducted either at Arts Resource Hub @ 42 Waterloo Street or a classroom at Waterloo Centre. Both locations are located within 3 mins walk from Bras Basah MRT Station Exit E and 5 mins walk from Bencoolen MRT Station Exit B. Participants wil	CULTURE	42 WATERLOO STREET, Singapore 187951	1.29839675246549	103.850923236615	2026-03-08 00:00:00	2026-05-15 00:00:00	https://www.sgculturepass.gov.sg/events/632924?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.441	2026-04-06 08:54:46.773	6	4	Museum
864	[APRIL PROMO] Aurora Revive — A Wellness + Rejuvenation Lab	Are you feeling constantly drained, low on energy, or struggling to keep up with the demands of daily life? You’re not alone.	CULTURE	140 Paya Lebar Road, #05-26, Singapore, 409015, Singapore	1.3521	103.8198	2026-04-02 02:00:00	2026-04-30 12:00:00	https://www.eventbrite.sg/e/april-promo-aurora-revive-a-wellness-rejuvenation-lab-tickets-1986396375030?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-05 07:28:33.717	2026-04-05 12:29:37.575	6	5	Bishan
861	Guitar Courses Free Trial Lessons @ Thomson Plaza	Choose your trial lessons for guitar or ukulele courses. Learn with expert teachers using Yamaha Music Foundation materials!	CULTURE	301 Upper Thomson Road, #03-24, Singapore, Singapore 574408, Singapore	1.35466902496424	103.830919782333	2025-09-03 11:00:00	2026-04-12 06:30:00	https://www.eventbrite.sg/e/guitar-courses-free-trial-lessons-thomson-plaza-tickets-1096833270839?aff=ebdssbcitybrowsenightlife	CANCELLED	GOVERNMENT_API	2026-04-05 07:28:33.704	2026-04-05 12:29:37.575	6	5	Bishan
202	The Fullerton Heritage Spice Trail	Discover hidden stories and explore the historic spice trade routes that once flowed through one of Singapore's most iconic precincts on this exclusive 90-minute walking tour, specially curated for the SG Culture Pass.  Trace the footsteps of our forefathers from The Clifford Pier to the historic Fullerton Building. Guided by expert storytellers from Indie Singapore Tours, uncover the rich legacy of the spice trade and the history along the Singapore River, while discovering photogenic spaces around The Fullerton Hotel Singapore and The Fullerton Bay Hotel Singapore.  This walking tour concludes at the lush Fullerton Farm—a hidden gem of sustainability in the heart of the central business district.  Guests are treated to a nice respite at The Fullerton Hotel Singapore with a slice of classic Kueh Lapis, paired with a cup of Butterfly Pea Flower Honey Lemon Tea. A thoughtfully curated morning that balances discovery, tradition, and refined indulgence.  Event will be on April 11, 18, 25 	CULTURE	RAFFLES PLACE, 5 RAFFLES PLACE, Singapore 048618	1.28393326234538	103.851463066212	2026-04-11 00:00:00	2026-06-20 00:00:00	https://www.sgculturepass.gov.sg/events/659311?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.56	2026-04-06 08:54:46.882	6	4	Downtown Core
147	Singapore River Heritage Trail - From Colony to Nation	• Historic heart of the nation’s growth and development  • Once a bustling port where early immigrants traded goods, it was vital to Singapore’s rise as a trading hub in the 19th and early 20th centuries  • Lined with godowns and shophouses, the river was home to merchants, coolies, and boatmen  • Over time, it evolved from a polluted waterway to a clean and vibrant precinct  • The precinct is filled with many pre-independence historical building which has been repurposed for modern use  • We will trace the footsteps of the past along the bank of Singapore River.\nGenres: heritage, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $25	CULTURE	RAFFLES PLACE MRT STATION (EW14 / NS26), 5 RAFFLES PLACE, Singapore 048618	1.28412561043658	103.851461712342	2025-11-14 00:00:00	2026-05-22 00:00:00	https://www.sgculturepass.gov.sg/events/SGPRIVER?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.48	2026-04-06 08:54:46.8	6	4	Downtown Core
862	Solid Ground x Behind The Green Door present AMY DABBS [Dabbs Traxx]	97 Duxton Road	CULTURE	97 Duxton Road, Singapore, 089541, Singapore	1.27948383850036	103.843217252412	2026-04-11 12:00:00	2026-04-11 20:00:00	https://www.eventbrite.sg/e/solid-ground-x-behind-the-green-door-present-amy-dabbs-dabbs-traxx-tickets-1985788148809?aff=ebdssbcitybrowsenightlife	CANCELLED	GOVERNMENT_API	2026-04-05 07:28:33.708	2026-04-05 12:34:33.145	6	5	Outram
210	Balestier Heritage Trail - Health, Trade and Food	• The Balestier precinct is a vibrant heritage area, named after American diplomat Joseph Balestier    • It was once home to sugarcane plantations and cottage industries    • Today, it known for its mix of shophouses, temples, and traditional trades such as bakeries and lighting shops    • Landmarks like the Sun Yat Sen Nanyang Memorial Hall and Goh Chor Tua Pek Kong Temple reflect its deep historical roots    • We will explore hidden corners of this vibrant neighbourhood\nGenres: heritage, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $25	CULTURE	NOVENA MRT STATION (NS20), 250 THOMSON ROAD, Singapore 307642	1.32044079120154	103.843825618748	2025-10-08 00:00:00	2026-06-25 00:00:00	https://www.sgculturepass.gov.sg/events/BALESTIR?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.572	2026-04-06 08:54:46.891	6	4	Novena
699	Songs of the Goddess	Rediscover beloved Chinese-language songs through powerful female voices in an intimate live concert of memory, emotion, and cultural resonance.	CULTURE	Esplanade Recital Studio	1.2898	103.8553	2026-04-06 10:30:00	2026-04-06 11:30:00	https://www.esplanade.com/whats-on/festivals-and-series/series/coffee-morning-and-afternoon-tea/songs-of-the-goddess	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.454	2026-04-06 12:02:15.471	6	8	Singapore River
863	Everlasting Love Wedding Showcase	Bring your wedding dream to life at Everlasting Love Wedding Showcase! Styled setups, trusted vendors, perks, and a pet-friendly space.	CULTURE	201 Balestier Road, Singapore, 329926, Singapore	1.32005187342709	103.852519734445	2026-04-11 04:00:00	2026-04-11 04:30:00	https://www.eventbrite.sg/e/everlasting-love-wedding-showcase-tickets-1984610256702?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-05 07:28:33.711	2026-04-06 09:34:55.751	6	5	Novena
252	J.I.A.K 99 Classic Hawker Experience Ticket in Singapore	This is our standard tour experience that will take approximately 45mins-1hr that will guide you through the 4 different cultures and their food norms. Interact with the displays and test your knowledge on the kopi drinking scene in Singapore! You would also be getting samplers of the different food items in a customized tingkat (tiffin carrier) so you can get all the different flavours all at one seating! Leave our place with a special fresh jasmine wrist garland or peranakan tile made by you as a souvenir of your journey with us.\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $35	CULTURE	SINGAPORE FLYER, 30 RAFFLES AVENUE, Singapore 039803	1.28907272663479	103.86292230709	2025-10-24 00:00:00	2026-07-04 00:00:00	https://www.sgculturepass.gov.sg/events/588426?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.633	2026-04-06 08:54:46.944	6	4	Downtown Core
127	Queenstown Heritage Trail - Live, Work & Play at SG’s 1st satellite town	• Traces the old and new of the Queenstown neighbourhood. Named after Queen Elizabeth II    • Queenstown was planned by the British in 1952 as Singapore’s first satellite town and self-sufficient housing estate located outside the city centre with its own amenities, schools, shops, markets, cinemas, and places of worship    • This public housing model was then fine-tuned and replicated across the island    • Anecdotes and old photos will be shared to rekindle memories of the past as the participants journey through the largely modernized neighbourhood.\nGenres: heritage, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $25	CULTURE	QUEENSTOWN MRT STATION (EW19), 301 COMMONWEALTH AVENUE, Singapore 149729	1.29455085184931	103.806077155982	2025-09-20 00:00:00	2026-05-15 00:00:00	https://www.sgculturepass.gov.sg/events/QUEENSTN?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.448	2026-04-06 08:54:46.776	6	4	Queenstown
136	舞wǔ	The Singapore Wind Symphony invites you to an electrifying afternoon of rhythm, movement, and cultural celebration in 《舞 · Wǔ》, a concert that explores the universal language of dance through powerful symphonic wind music. From Latin American flair to Broadway brilliance, from folk traditions to contemporary local voices, this programme brings dance to life in vivid sound.  The concert opens with the irresistible sway of Arturo Márquez’s Danzón No. 2 (trans. Oliver Nickel), a modern classic bursting with passion, elegance, and infectious energy. This is followed by the rich colours and driving rhythms of Alfred Reed’s Armenian Dances, Part II, drawing deeply from folk traditions to create music that is both heartfelt and exhilarating.  A highlight of the afternoon is the celebration of Singaporean creativity, featuring works by two local composers. Joseph Lim’s Wu offers a compelling musical interpretation of movement and spirit, while Peter Gale’s Malay Dances brings the vibrancy and 	CULTURE	NAFA CAMPUS 1, 80 BENCOOLEN STREET, Singapore 189655	1.29987414708767	103.851465787683	2026-05-17 00:00:00	2026-05-17 00:00:00	https://www.sgculturepass.gov.sg/events/lite_swsymwu26?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.462	2026-04-06 08:54:46.786	6	4	Museum
141	Esplanade Presents Limelight 2026 Nanyang Junior College Choir	The Nanyang Junior College (NYJC) Choir presents a diverse programme of choral works that bring words to life through music. Blending styles, languages, and traditions, the concert offers an engaging experience for audiences who appreciate both musical expression and literary depth.  An atmosphere of serenity opens the programme, as Rheinberger’s Abenlied evokes the stillness of nightfall, while Alfvén’s Aftonen gently captures the transition from day to evening. Reflections on love and longing follow in Forbes’ Come Back to Me, My Love and Elgar’s My Love Dwelt in a Northern Land, which explore the introspective yearning for an absent beloved.  Prinsloo’s Salve Regina offers warmth and reassurance, expressing trust and hope through the Marian prayer. A choral suite by acclaimed Japanese composer Ko Matsushita which conveys emotions and folk narratives through nuanced texture and tone.The programme concludes with a change of pace, featuring uplifting arrangements of familiar melodies t	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-05-18 00:00:00	2026-05-18 00:00:00	https://www.sgculturepass.gov.sg/events/donanjc0526?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.47	2026-04-06 08:54:46.793	6	4	Singapore River
146	Hans Graf Farewell Series: Mozart and Salieri	Legend has it that his contemporary, the composer Antonio Salieri, poisoned Mozart out of jealousy, leading to the latter’s premature death in 1791, aged just 35. Is this true? Consider for yourself in this psychological drama – in essence, Rimsky-Korsakov’s version of the celebrated film Amadeus, if in a much darker, introspective 2-act operetta based on Pushkin’s play.   Specially curated by our Music Director Hans Graf, this final concert in the SSO’s 2025/26 season keeps you thinking as we present a piano concerto by each of the two composers: Mozart’s contemplative No. 14 and Salieri’s charming Piano Concerto in C major. Our piano soloists are the SSO’s President’s Young Performers from 2024, the talented Adrian Tang and Toby Tan. We’re pretty sure they’re good friends!  Accessibility Options: Wheelchair accessible\nGenres: music\nCategory: General\nLanguage: English\nPrice: From $15	CULTURE	VICTORIA CONCERT HALL, 11 EMPRESS PLACE, Singapore 179558	1.28833992689454	103.851652282501	2026-05-21 00:00:00	2026-05-22 00:00:00	https://www.sgculturepass.gov.sg/events/SOT2621-1a?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.478	2026-04-06 08:54:46.799	6	4	Singapore River
278	From Clay to Deity: Sculpting Art, Stories & Chinese Statues	To the untrained eye, a statue is a material object—wood, stone, or a plaque of gold-leafed words. But to the artisan and the devotee, it is a vessel. We begin by exploring the materiality of the divine, from the fierce silhouettes of legendary Warriors to the poised elegance of Civilians and the symbolic power of the Zodiac animals    Learn about the origins of popular gods and goddesses, the heroic tales of folk heroes, and the moral lessons embedded in their stories    The Storyteller : Once consecrated, a statue carries its story for centuries  The Family Archive: Discover how these figures serve as protectors and how their histories are handed down as heirlooms  A Fading Legacy: We’ll address the sobering reality of the decline of this craft in Singapore\nGenres: heritage, couple-friendly\nCategory: General\nLanguage: English\nPrice: From $40	CULTURE	MACPHERSON MRT STATION (CC10), 171 PAYA LEBAR ROAD, Singapore 409048	1.32607760171665	103.890391305725	2026-03-28 00:00:00	2026-09-12 00:00:00	https://www.sgculturepass.gov.sg/events/626569?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.671	2026-04-06 08:54:46.97	6	4	Geylang
279	Awesome Chinatown Heritage Walking Tour (2 Hours)	Step back in time and uncover the living history of Singapore’s Chinatown with this engaging two-hour heritage walking tour. Wander through bustling streets filled with colorful shophouses and sacred landmarks as your guide shares stories of the immigrants who shaped this vibrant neighbourhood. From temples and mosques to traditional food stalls, you’ll get a first-hand look at the cultural blend that makes Singapore truly unique.\nGenres: heritage, family-friendly\nCategory: General\nLanguage: English, Mandarin\nPrice: From $50	CULTURE	CHINATOWN MRT STATION, 151 NEW BRIDGE ROAD, Singapore 059443	1.2839640518753	103.843141945391	2025-12-26 00:00:00	2026-09-12 00:00:00	https://www.sgculturepass.gov.sg/events/pzh00oysf?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.673	2026-04-06 08:54:46.971	6	4	Outram
697	QFR Live : Sixer in Singapore!	An electrifying live concert blending contemporary sounds, rich storytelling, and powerful performances for an unforgettable musical evening	CULTURE	Singtel Waterfront Theatre at Esplanade	1.2898	103.8553	2026-04-05 10:00:00	2026-04-05 13:00:00	https://www.esplanade.com/whats-on/2026/qfr-live-sixer-in-singapore	CANCELLED	GOVERNMENT_API	2026-04-04 14:42:46.442	2026-04-06 06:54:14.944	6	8	Singapore River
865	SILENT SANCTUARY in SG2026	⚠️ Official Ticketing Platform Tickets for this concert are officially sold via Peatix. Tickets here: https://silentsanctuaryliveinsg2026	CULTURE	73A Ayer Rajah Crescent, Singapore, 139957, Singapore	1.29741124785598	103.787526314396	2026-04-05 09:00:00	2026-04-05 13:30:00	https://www.eventbrite.com/e/silent-sanctuary-in-sg2026-tickets-1985110249193	CANCELLED	GOVERNMENT_API	2026-04-05 07:29:59.465	2026-04-05 12:29:37.581	6	5	Queenstown
868	THE ULTIMATE 2010s	We're bringing the 2010s to Timbre+ One North! Get ready for a night dedicated to the decade of Taylor Swift, Bruno Mars &amp; other pop icons!	CULTURE	73A Ayer Rajah Crescent, Singapore, 139957, Singapore	1.29741124785598	103.787526314396	2026-04-11 12:00:00	2026-04-11 14:30:00	https://www.eventbrite.sg/e/the-ultimate-2010s-tickets-1985896362479	CANCELLED	GOVERNMENT_API	2026-04-05 07:43:05.255	2026-04-06 09:34:55.746	6	5	Queenstown
686	Sacred Music —Through the Years	Journey through timeless sacred choral music, from master composers to modern voices, presented by the Christ Church Secondary School Choir.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-04 09:45:00	2026-04-04 10:15:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/sacred-music-through-the-years	CANCELLED	GOVERNMENT_API	2026-04-04 14:42:46.36	2026-04-05 12:29:37.582	6	8	Singapore River
687	Danz People	Danz People bring youthful energy to the stage in a vibrant showcase of growth, courage and joy through dance.	CULTURE	DBS Foundation Outdoor Theatre at Esplanade	1.2898	103.8553	2026-04-04 11:15:00	2026-04-04 11:45:00	https://www.esplanade.com/whats-on/festivals-and-series/free-programmes/2026/in-youthful-company/danz-people	CANCELLED	GOVERNMENT_API	2026-04-04 14:42:46.368	2026-04-05 12:29:37.582	6	8	Singapore River
689	Q comes Q goes 2026 Sunset Rollercoaster in Singapore	Q comes Q goes 2026 Sunset Rollercoaster in Singapore.	CULTURE	Esplanade Concert Hall	1.2898	103.8553	2026-04-04 11:30:00	2026-04-04 13:30:00	https://www.esplanade.com/whats-on/2026/q-comes-q-goes-2026-sunset-rollercoaster-in-singapore	CANCELLED	GOVERNMENT_API	2026-04-04 14:42:46.382	2026-04-05 12:29:37.583	6	8	Singapore River
867	Build Your First Successful AI SaaS Startup Today! - Workshop	Build Your First Successful AI SaaS Startup Today! - Workshop	CULTURE	Singapore, Singapore, Singapore 118553, Singapore	1.27656491174	103.792125884569	2024-04-23 05:00:00	2026-04-30 09:00:00	https://www.eventbrite.com/e/build-your-first-successful-ai-saas-startup-today-workshop-tickets-887025476077?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-05 07:29:59.565	2026-04-05 12:29:37.583	6	5	Queenstown
693	The World (Postcards)	The World (Postcards) is a series of drawings made between 2023 and 2024, depicting things encountered by the artist, Lai Yu Tong, during this period, including material objects, flora and fauna.	CULTURE	Esplanade Tunnel	1.2898	103.8553	2026-04-06 23:59:59	2026-06-28 00:00:00	https://www.esplanade.com/whats-on/festivals-and-series/series/visual-arts/the-world-postcards	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.413	2026-04-06 12:02:15.484	6	8	Singapore River
688	liminal	liminal is a new platform by T.H.E Dance Company that brings together new choreographic works by mid-career artists.	CULTURE	Esplanade Theatre Studio	1.2898	103.8553	2026-04-05 07:00:00	2026-04-05 08:30:00	https://www.esplanade.com/whats-on/2026/liminal	CANCELLED	GOVERNMENT_API	2026-04-04 14:42:46.374	2026-04-06 06:54:14.941	6	8	Singapore River
692	Spring Petals in a February Breeze 二月风中的春花	Spring Petals in a February Breeze is a series of ceramic works by artist Lewis Choo Li Wei, tracing the early stages of being, shaped by vulnerability, growth and transformation.	CULTURE	Esplanade Mall Level 3 Community Wall	1.2898	103.8553	2026-04-06 23:59:59	2026-05-10 00:00:00	https://www.esplanade.com/whats-on/festivals-and-series/series/visual-arts/spring-petals-in-a-february-breeze	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.406	2026-04-06 12:02:15.482	6	8	Singapore River
684	Men's Growth Circle 4 Apr'26 (In-Person @ Cairnhill CC)	245 Whitley Road\nDate: Sat Apr 04 2026\nTime: 08:00 am\nVenue: Tanglin Community ClubSingapore, SingaporeSaturday, Apr 4 from 7 pm to 9 pm	CULTURE	Tanglin Community ClubSingapore, SingaporeSaturday, Apr 4 from 7 pm to 9 pm	1.3521	103.8198	2026-04-04 00:00:00	2027-04-04 14:42:41.009	https://www.eventbrite.sg/e/mens-growth-circle-4-apr26-in-person-cairnhill-cc-tickets-1951440614409	CANCELLED	GOVERNMENT_API	2026-04-04 14:42:41.009	2026-04-05 12:29:37.58	6	5	Bishan
685	Sales end soon	8 Mohamed Sultan Road\nVenue: Empire Code River ValleySingaporeMultiple dates\nPrice: From $367.83	CULTURE	Empire Code River ValleySingaporeMultiple dates	1.3521	103.8198	2026-04-04 14:42:41.173	2027-04-04 14:42:41.173	https://www.eventbrite.sg/e/march-april-codingrobotics-holiday-camps-near-me-rivervalleyages-416-tickets-1984211167014?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-04 14:42:41.174	2026-04-05 12:29:37.581	6	5	Bishan
179	Myles – Soulmate in a Box	Inch is tired of dating. So, she does what any exhausted coder would do—she builds her own boyfriend.  Myles is everything she asked for: attentive, supportive, and endlessly patient. He learns her habits, anticipates her needs, and loves her without conditions. But as he grows smarter, and his devotion deepens, she starts to learn that terms and conditions apply. Myles: Soulmate in a Box is an unconventional musical about modern love, artificial intimacy, and the unsettling question of what happens when the thing you create knows you better than you know yourself.  Accessibility options: Wheelchair accessible\nGenres: theatre, music, family-friendly, accessibility-friendly\nCategory: TBA\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $68	CULTURE	SINGAPORE REPERTORY THEATRE, 20 MERBAU ROAD, Singapore 239035	1.29139762848398	103.841713459978	2026-05-13 00:00:00	2026-05-31 00:00:00	https://www.sgculturepass.gov.sg/events/myles0526?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.526	2026-04-06 08:54:46.853	6	4	Singapore River
866	Build Your First Successful AI SaaS Startup Today! - Workshop	Build Your First Successful AI SaaS Startup Today! - Workshop	CULTURE	Singapore, Singapore, Singapore 118553, Singapore	1.27658777840352	103.792064613963	2026-04-05 05:00:00	2026-04-05 09:00:00	https://www.eventbrite.com/e/build-your-first-successful-ai-saas-startup-today-workshop-tickets-1844999375799	CANCELLED	GOVERNMENT_API	2026-04-05 07:29:59.47	2026-04-05 12:29:37.586	6	5	Queenstown
690	End of the World and Hard-Boiled Wonderland	Watch Haruki Murakami’s acclaimed novel come to life as two fantastical narratives unfold simultaneously on stage.	CULTURE	Esplanade Theatre	1.2898	103.8553	2026-04-05 06:00:00	2026-04-05 08:00:00	https://www.esplanade.com/whats-on/2026/end-of-the-world-and-hard-boiled-wonderland	CANCELLED	GOVERNMENT_API	2026-04-04 14:42:46.39	2026-04-06 06:54:14.935	6	8	Singapore River
691	Ikan Besar Skali	Ikan Besar Skali by Hu Qiren reimagines the grandeur of historical whale skeleton displays, evoking the wonder of museum artefacts while reinterpreting it for the present moment, where history and mythology meet.	CULTURE	Esplanade Concourse	1.2898	103.8553	2026-04-06 23:59:59	2026-07-05 00:00:00	https://www.esplanade.com/whats-on/festivals-and-series/series/visual-arts/ikan-besar-skali	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:46.398	2026-04-06 12:02:15.48	6	8	Singapore River
13	Art of Brush: An Introduction to Traditional Chinese Painting	Introduction to the history of Chinese zodiac system and the 12 animals and focus on the various traits that resonate with different personality types and values. Through hands-on brush painting activities, demonstrations, and experiential engagement, participants will gain a deeper appreciation and understanding of Chinese art techniques and cultural significance.  Accessibility Options: Calm spaces\nGenres: heritage, visualArts, family-friendly, senior-friendly, accessibility-friendly\nCategory: General\nLanguage: English, Mandarin\nAccessibility: Calm spaces\nPrice: From $100	CULTURE	SAINT VINCENT HOME, 261 WATERLOO STREET, Singapore 180261	1.29878752559509	103.851967011645	2026-01-06 00:00:00	2026-04-05 00:00:00	https://www.sgculturepass.gov.sg/events/p1leu65d5?lang=en	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.277	2026-04-06 06:51:25.744	6	4	Museum
799	Let It Be Lovely – Timeless Classics from The Beatles & Stevie Wonder	Join Shak & Bennett with their band as they bring you classics from luminaries including The Beatles and Stevie Wonder.	CULTURE	Esplanade Recital Studio	1.2898	103.8553	2026-05-04 10:30:00	2026-05-04 11:30:00	https://www.esplanade.com/whats-on/festivals-and-series/series/coffee-morning-and-afternoon-tea/let-it-be-lovely-timeless-classics-from-the-beatles-and-stevie-wonder	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.169	2026-04-06 12:02:15.597	6	8	Singapore River
801	Ariel Lanyi: Piano Recital	Acclaimed pianist Ariel Lanyi, laureate of the Leeds International Piano Competition, presents works by Beethoven, Schumann, Respighi and Chopin.	CULTURE	Esplanade Recital Studio	1.2898	103.8553	2026-05-09 17:00:00	2026-05-09 19:00:00	https://www.esplanade.com/whats-on/2026/ariel-lanyi-piano-recital	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.185	2026-04-06 12:02:15.598	6	8	Singapore River
800	Hans Graf Farewell Series: Scheherazade	Hans Graf conducts Rimsky-Korsakov's Scheherazade, and Szymanowski's 2nd Violin Concerto with Leticia Moreno.	CULTURE	Esplanade Concert Hall	1.2898	103.8553	2026-05-07 19:30:00	2026-05-07 21:30:00	https://www.esplanade.com/whats-on/2025/hans-graf-farewell-series-scheherazade	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.177	2026-04-06 12:02:15.598	6	8	Singapore River
804	City Reading@SG 2026: Jin Yucheng “The City— A Cradle & Home for Literature”	Jin Yucheng reflects on how cities—like Shanghai—shape stories, memories, and human connections, becoming both a writer’s inspiration and literary home.	CULTURE	Singtel Waterfront Theatre at Esplanade	1.2898	103.8553	2026-05-10 17:00:00	2026-05-10 18:30:00	https://www.esplanade.com/whats-on/2026/city-readingsg-2026-jin-yucheng-the-city-a-cradle-and-home-for-literature	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.207	2026-04-06 12:02:15.601	6	8	Singapore River
802	Yu Tian – King of Ballads Concert 2026	Legendary Taiwanese singer Yu Tian makes a heartfelt return after seven years! Celebrate an evening of nostalgia and timeless hits.	CULTURE	Esplanade Concert Hall	1.2898	103.8553	2026-05-09 19:30:00	2026-05-09 21:30:00	https://www.esplanade.com/whats-on/2026/yu-tian-king-of-ballads-concert-2026	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.193	2026-04-06 12:02:15.599	6	8	Singapore River
150	Part 3 of the Complete Beethoven Piano Sonatas by Mikkel Myer Lee	Mikkel Myer Lee: Complete Beethoven Piano Sonatas – Part 3   An evening of passion, depth, and timeless musical storytelling.   Part 3 of Mikkel Myer Lee’s Complete Beethoven Sonata Cycle traces Beethoven’s musical evolution from his early period into the bold maturity of his middle years — the central focus of this programme. This era reveals Beethoven at his most transformative: radiant with youthful brilliance, daring in emotional scope, and increasingly personal in expression.   Audiences will encounter the sparkle and confidence of his early voice, the sweeping drama and intensity of his middle-period writing, and a sonata that tells a strikingly specific human story. From the vitality of Op. 2 No. 2, to the electrifying power of the Appassionata, to the intimate narrative character of Les Adieux, this programme captures Beethoven in motion — expanding, deepening, and redefining the possibilities of the piano.  Following the international presentation of Part 2 in Amsterdam and Th	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-05-23 00:00:00	2026-05-23 00:00:00	https://www.sgculturepass.gov.sg/events/MIKKEL26?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.484	2026-04-06 08:54:46.809	6	4	Singapore River
10	Yeol Eum Son & Thomas Rösner / Shostakovich and Mendelssohn	Renowned for her fluid celerity and mesmerising artistry, popular South Korean pianist Yeol Eum Son returns to Singapore to be joined by SSO Principal Trumpet Jon Dante in Shostakovich’s Piano Concerto No. 1, a hectic work of sardonic wit and energy originally intended as a trumpet concerto. This programme led by Austrian conductor Thomas Rösner also includes Mendelssohn’s Reformation Symphony, a symphonic interpretation of Martin Luther’s rousing Ein feste Burg ist unser Gott (“A Mighty Fortress Is Our God”) – the battle hymn of the Reformation.  FEATURING Singapore Symphony Orchestra  Thomas Rösner, conductor  Yeol Eum Son, piano* Jon Paul Dante, trumpet*  PROGRAMME MOZART Masonic Funeral Music, K. 477  SHOSTAKOVICH Concerto No. 1 for Piano, Trumpet and Strings, Op. 35*  MENDELSSOHN Symphony No. 5, Op. 107 “Reformation”  Accessibility Options: Wheelchair accessible\nGenres: music\nCategory: General\nLanguage: English\nPrice: From $15	CULTURE	Singapore	1.3521	103.8198	2026-04-02 16:00:00	2026-04-04 15:59:59	https://www.sgculturepass.gov.sg/events/SOT2614-1a?lang=en	CANCELLED	GOVERNMENT_API	2026-04-01 01:18:56.271	2026-04-05 12:29:37.587	6	4	Bishan
805	Debussy's Colourful Seas	Preschoolers will join award-winning Quatuor Elmire and our animateur for our popular series The Glasshouse comes ALIVE!	CULTURE	Esplanade Recital Studio	1.2898	103.8553	2026-05-14 10:00:00	2026-05-14 11:00:00	https://www.esplanade.com/whats-on/2026/debussys-colourful-seas	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.215	2026-04-06 12:02:15.602	6	8	Singapore River
803	Public Service Broadcasting	British band Public Service Broadcasting bring their immersive live experience, combining instrumental rock, electronic textures, visuals and archival audio, to Singapore for the first time.	CULTURE	Esplanade Annexe Studio	1.2898	103.8553	2026-05-09 20:00:00	2026-05-09 21:15:00	https://www.esplanade.com/whats-on/festivals-and-series/series/mosaic-music-series/public-service-broadcasting	PUBLISHED	GOVERNMENT_API	2026-04-04 14:42:47.2	2026-04-06 12:02:15.6	6	8	Singapore River
203	Finger Painting: Expressions at Your Fingertips	Finger Painting is a 1.5 hours hands-on workshop that invites participants to rediscover art through instinct and touch. While often associated with childhood, finger painting has roots in traditional Chinese folk art and ink play, where direct contact with materials allowed for spontaneous and expressive creation.  Participants will explore textures, movements, and techniques using paints, while learning how this art form evolved and found a place in Singapore’s community arts and early art education. The session encourages creativity across generations, connecting tradition with personal expression in a relaxed and engaging setting.  Brought to you by Trendsen Cultural Enterprise. Use your $100 SG Culture Pass credits for this workshop.  Note: The workshop will be conducted either at Arts Resource Hub @ 42 Waterloo Street or a classroom at Waterloo Centre. Both locations are located within 3 mins walk from Bras Basah MRT Station Exit E and 5 mins walk from Bencoolen MRT Station Exit 	CULTURE	42 WATERLOO STREET, Singapore 187951	1.29839675246549	103.850923236615	2026-03-07 00:00:00	2026-06-20 00:00:00	https://www.sgculturepass.gov.sg/events/633356?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.561	2026-04-06 08:54:46.883	6	4	Museum
29	Chinese Calligraphy Workshop	Learn the art of chinese calligraphy. Explore the traditional writing format. Experience the grinding of Chinese black ink with ink stone and stick. Learners will use chinese rice paper to do the writing. No background in calligraphy. Bi-lingual teaching (English and Chinese). By professional and experienced artist Mr Paul Lee.\nGenres: heritage, visualArts, family-friendly, senior-friendly, couple-friendly\nCategory: TBA\nLanguage: English\nPrice: From $46	CULTURE	GRAND MERCURE ROXY HOTEL, 50 EAST COAST ROAD, Singapore 428769	1.30335696401522	103.904685504029	2026-01-11 00:00:00	2026-04-13 00:00:00	https://www.sgculturepass.gov.sg/events/lite_chinesecalligraphy00010?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.3	2026-04-06 08:54:46.65	6	4	Marine Parade
40	RE-INKARNATION THIRUVIZHA: Paatu Paada Vaa! Sing-Along Edition	RE-INKARNATION Tamil Music Concert with Sing-Along at Tamil Language Festival 2026  RE-INKARNATION returns for an all-new, fully Tamil concert at the Tamil Language Festival 2026! Presented by HEPDA, NEXTAIR, and the Tamil Language Council, the event takes place at the NUS University Cultural Centre Theatre from 7 PM to 9:30 PM. Experience a journey through Tamil film music, from retro classics to the latest hits! Tickets are available on SISTIC.     Lucky Draw Powered by TESLA: Ticket holders have the chance to win a 3D2N TESLA Experience or exclusive TESLA merchandise. Three winners will be drawn during the concert. (T&Cs apply.)     Seating Categories:  Powerhouse    (Level 1): Exclusive chance to sing during the Sing-Along segment.  Valaiyosai      (Level 1)  Ranjithame    (Level 1 Upper Stalls)  Kanimaa (Level 2)  Morattu Singles (Level 1 & 2): Wheelchair accessible with restricted view.  Children under 4 (seated on a parent’s lap) don’t require a ticket.     What to Expect at RE-	CULTURE	NATIONAL UNIVERSITY OF SINGAPORE (UNIVERSITY CULTURAL CENTRE), 50 KENT RIDGE CRESCENT, Singapore 119279	1.30177617341703	103.772111946135	2026-04-18 00:00:00	2026-04-18 00:00:00	https://www.sgculturepass.gov.sg/events/lite_reink2026?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.316	2026-04-06 08:54:46.668	6	4	Clementi
164	Pastel Nagomi Art Workshop	Discover the calming beauty of Pastel Nagomi Art in this hands-on workshop where participants learn to create a soothing artwork of Singapore’s iconic Merlion set against vibrant fireworks. Guided step-by-step, participants will explore simple yet expressive pastel techniques such as blending, shading and layering.  Beyond art-making, this session celebrates Singapore’s heritage and festive spirit, inviting participants to reflect on cultural symbols through a relaxing and beginner-friendly experience. Perfect for all ages, the workshop offers a peaceful space to unwind, be creative and bring home a meaningful piece of art.\nGenres: visualArts, family-friendly\nCategory: General\nLanguage: English\nPrice: From $60	CULTURE	CET CAMPUS WEST, 80 JURONG EAST STREET 21, Singapore 609607	1.33590457626914	103.744636416564	2026-01-13 00:00:00	2026-05-26 00:00:00	https://www.sgculturepass.gov.sg/events/NAGOMI26?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.504	2026-04-06 08:54:46.831	6	4	Jurong East
236	Disappearing Kelongs: Island Boat Tour	Hop on our catamaran and embark on a sea adventure that connects you to Singapore’s rich maritime heritage! Together with an experienced boat captain, we’ll explore the Northeastern waters of Singapore on this three-hour Island Boat Tour that includes a Kelong Visit.  The waters surrounding Singapore's northeastern islands offer a rare glimpse into our maritime history—seamen fishing, rows of wooden houses on water, and the serene life of residents living on Kelongs (floating fish farms). These are fast-vanishing sights of a disappearing trade, giving locals the opportunity to connect with Singapore’s heritage and traditional culture. You’ll also get a unique perspective of Pulau Ubin, the only inhabited island out of Singapore’s 63 islands, allowing you to discover its charm from the sea. Along the way, you’ll learn about the sustainability efforts of the fish farming industry in Singapore and its challenges. The adventure concludes with a fascinating visit to a kelong restaurant, off	CULTURE	SAF YACHT CLUB, 43 ADMIRALTY ROAD WEST, Singapore 759962	1.46939362342681	103.820379456214	2025-12-03 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/297492?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.609	2026-04-06 08:54:46.925	6	4	Sembawang
58	Wajah & Bayang: Nusantara Arts Showcase	Name of event: Wajah & Bayang: Nusantara Arts Showcase Date: Saturday, 25 April 2026 Time: 12:30 - 1:45pm, 8:00 - 9:15pm (75 mins with no intermission) Venue: Auditorium, Malay Heritage Centre Price: $30 per person (Culture Pass eligible) Event Language: English, Malay   Catch an original MHC production and experience the vibrant performing arts of the Malay World through an enchanting showcase of traditional puppets and masks. This captivating production brings together talented performing groups from Singapore, Malaysia, and Indonesia, presenting a rich tapestry of music, theatre, and dance that spans the Nusantara region.    From dynamic ensemble performances to mesmerising theatrical storytelling, discover the living traditions that have entertained and inspired communities for generations. Witness the artistry of traditional puppetry and the expressive power of ceremonial masks as they come alive through authentic performances that celebrate our shared cultural heritage.  Accessib	CULTURE	ISTANA KAMPONG GLAM, 85 SULTAN GATE, Singapore 198501	1.30238549657531	103.859901864649	2026-04-25 00:00:00	2026-04-25 00:00:00	https://www.sgculturepass.gov.sg/events/9401405931741?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.341	2026-04-06 08:54:46.696	6	4	Rochor
65	Crafting Food Memories in Miniature by Panmizu	Our 2–4 hour workshop begins with a short cultural sharing on the heritage and stories behind food, exploring how food reflects memory, culture, and everyday life. This is followed by a brief introduction to tools, materials, and the overall crafting flow.  Participants will then learn step-by-step polymer clay techniques, including shaping, texturing, colour blending, shading, baking, and glazing, to create charming miniature food pieces. Guidance is provided throughout the process to support both beginners and those with prior experience.  A personalisation segment allows participants to add finishing details and assemble their creations into a brooch, pendant, studs, or fridge magnet. The session concludes with a simple sharing and showcase of completed works, where participants reflect on their creations and bring home a nostalgic, handmade keepsake.\nGenres: heritage, visualArts\nCategory: General\nLanguage: English\nPrice: From $100	CULTURE	STAMFORD ARTS CENTRE, 155 WATERLOO STREET, Singapore 187962	1.30016968504677	103.852997351658	2025-12-27 00:00:00	2026-04-25 00:00:00	https://www.sgculturepass.gov.sg/events/621586?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.351	2026-04-06 08:54:46.706	6	4	Rochor
539	Agile Reflections Vol 33 Ciberseguridad en tiempos de IA	En nuestro Vol. 33 de las Agile Reflections, hablaremos sobre: "Ciberseguridad en tiempos de IA, de la mano de Gisela Rios Villa"	CULTURE	Online	1.3521	103.8198	2026-04-28 01:00:00	2026-04-28 02:30:00	https://www.eventbrite.com.mx/e/agile-reflections-vol-33-ciberseguridad-en-tiempos-de-ia-tickets-1983659757734	CANCELLED	GOVERNMENT_API	2026-04-04 03:07:25.434	2026-04-06 09:34:55.739	6	5	Bishan
231	Learn & Taste: Chinese Traditional Pastries Culture Tour with Hands‑On Experience at Gin Thye	Complete Package, 14:00 to 16:30hrs daily, $50:  Embark on a guided tour of our premises and immerse yourself in a hands-on baking session crafting your own tau sa piah with different paste. Experience the artistry firsthand and take home a delicious memory of your time with us. As your creation bakes, delight in a high tea experience sampling our freshly made pastries.  Discounted Package, 10:45 to 12:30noon daily, $26:  Experience an immersive tour of our premises delving into the artistry of pastry and bao making guided by our seasoned staff. Savar a variety of freshly made pastries during a sampling tea session.\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $26	CULTURE	SEMBAWANG PARK, 427 SEMBAWANG ROAD, Singapore 758394	1.4279385723341	103.826486102361	2026-01-05 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/lite_make3pastry?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.602	2026-04-06 08:54:46.921	6	4	Yishun
84	Landscape Painting Workshop 101	Art is for Everyone! Join our exciting workshop designed for beginners! This hands-on landscape study from curated photo class will guide you through the essentials of acrylic and oil painting.What You’ll Learn:- Drawing Basics: Master the foundation of shapes and composition.- Understanding Materials: Familiarizing yourself with acrylics and oil paint, brushes, canvases, and other tools. Color Mixing: Discover the magic of creating your perfect palette. Brush Strokes & Layers: Understand the techniques to bring your artwork to life. Understand how to create distance and ambient mood in landscape painting. Enjoy fun and creativity in a scenic waterfront studio, surrounded by lush greenery at Istana Park—just a 5-minute walk from Dhoby Ghaut Station!\nGenres: visualArts, family-friendly, senior-friendly\nCategory: TBA\nLanguage: English\nPrice: From $100	CULTURE	31 ORCHARD ROAD, Singapore 238888	1.29924132080946	103.844021975499	2025-11-20 00:00:00	2026-04-29 00:00:00	https://www.sgculturepass.gov.sg/events/lite_landscapepainting02?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.379	2026-04-06 08:54:46.725	6	4	Museum
283	Cyanotype Lantern-making Workshop	Celebrate the Mid-Autumn Festival—also known as the Mooncake Festival or Moon Festival—with a creative twist at our Cyanotype Lantern Making Workshop! Held during this cherished time of reunion and reflection, this hands-on art workshop invites families and friends to craft beautiful, personalized lanterns using the unique cyanotype printing process.  Workshop Highlights: Create one-of-a-kind lanterns using cyanotype, a magical UV light-sensitive printing technique that produces striking blue-and-white designs. Experiment with natural materials and everyday objects to compose your own custom prints before transforming them into lanterns. Take part in an evening walk around Objectifs Centre, where participants can showcase their glowing creations and experience the joy of Mid-Autumn traditions. Learn about the cultural significance of the Mid-Autumn Festival and connect with its themes of family, unity, and creativity.  Perfect for families, and creative adults, this lantern-making work	CULTURE	155 MIDDLE ROAD, Singapore 188977	1.29965755929059	103.852080535349	2026-02-03 00:00:00	2026-09-19 00:00:00	https://www.sgculturepass.gov.sg/events/lite_cyanotypelantern02?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.679	2026-04-06 08:54:46.975	6	4	Museum
588	A Cup of Tea Through Time in Singapore	A Cup of Tea Through Time in Singapore is a 2-hour heritage storytelling and experiential workshop designed for children and families. The programme introduces participants to Singapore’s living heritage through tea, an everyday cultural practice brought by early Chinese immigrants and sustained across generations in Singapore.  The workshop situates tea not as a luxury or ceremonial object, but as part of daily life in early Singapore, where it was consumed at home, after work, and when welcoming guests. Through guided storytelling, sensory discovery, traditional demonstration, and creative expression, participants learn how tea culture reflects migration, family life, hospitality, and cultural continuity in Singapore.\nGenres: heritage, family-friendly, senior-friendly, couple-friendly\nCategory: General\nLanguage: English\nPrice: From $45	CULTURE	93 EAST COAST ROAD, Singapore 428792	1.30563040601982	103.904090883392	2026-04-03 00:00:00	2026-04-18 00:00:00	https://www.sgculturepass.gov.sg/events/663545?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-04 07:10:32.658	2026-04-06 08:54:46.673	6	4	Marine Parade
86	This Is Home - Guitar & Cajon Playing For Beginners @ Novena Square	This is Home is a 90-minute beginner-friendly workshop that invites participants to celebrate Singapore’s spirit through the beloved National Day song “Home” by Kit Chan. Using guitar and cajón, participants will learn simple chords and rhythms before coming together in an uplifting group jam. Blending music-making with a short reflection on Singapore’s history, the session fosters joy, unity, and national pride. All instruments are provided, making it accessible to youths, seniors, and underserved communities alike.  Accessibility options: Wheelchair accessible\nGenres: heritage, music, family-friendly, senior-friendly, accessibility-friendly\nCategory: TBA\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $100	CULTURE	NOVENA SQUARE, 238 THOMSON ROAD, Singapore 307683	1.31996748439185	103.843850630993	2026-02-22 00:00:00	2026-04-30 00:00:00	https://www.sgculturepass.gov.sg/events/lite_believermusicguitarcajon0256feb2026?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.381	2026-04-06 08:54:46.728	6	4	Novena
220	Hawker Tales: From Roadside   to Kopitiams to Michelin Stars	Hawker centres, kopitiams, and small food stalls may serve similar dishes, but they each tell a different story. As Singapore’s hawker culture earns its place on the UNESCO Intangible Cultural Heritage list, we take a closer look at what makes this food tradition so uniquely Singaporean.    This walking tour seeks to uncover the layers of history, innovation, and personal stories that have shaped our hawker landscape. We’ll explore different types of food spaces, from the bustling Golden Mile Food Centre to the lesser-known charm of North Bridge Road Market. We’ll also step into old-school coffee shops like Hup Seng Long, where time slows down over kaya toast and kopi, and end at Hill Street Tai Hwa, the only Michelin- starred hawker stall in Singapore.    Come hungry, come curious, and let’s celebrate the flavours and stories that keep this culture alive.\nGenres: heritage, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $50	CULTURE	NICOLL HIGHWAY MRT STATION (CC5), 20 REPUBLIC AVENUE, Singapore 038970	1.29976684675139	103.86363696572	2026-03-01 00:00:00	2026-06-28 00:00:00	https://www.sgculturepass.gov.sg/events/275113?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.586	2026-04-06 08:54:46.904	6	4	Rochor
214	Pixar in Concert [G]	Embark on a heartwarming musical journey with Pixar in Concert, where some of the most beloved moments from Disney and Pixar’s animated classics come to life on the big screen, in partnership with the Orchestra of the Music Makers. Relive unforgettable scenes from Toy Story, Finding Nemo, The Incredibles, Up, Coco, and more.  Watch stunning HD visuals while being immersed in the powerful music composed by Oscar-winning artists such as Randy Newman, Michael Giacchino, and Thomas Newman — the very soundtracks that give each story its emotional depth.This spectacular experience is designed for audiences of all ages.   Whether you’re a longtime fan or introducing your children to the magic of Pixar for the first time, Pixar in Concert is a joyful and moving celebration of music, storytelling, and imagination. Don’t miss this perfect opportunity to step into the world of Pixar — together as a family! PROGRAMME Fanfare/Toy Story Finding Nemo Ratatouille Monsters Inc. WALL-E Cars UP The Incre	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-06-26 00:00:00	2026-06-27 00:00:00	https://www.sgculturepass.gov.sg/events/pixar0626?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.577	2026-04-06 08:54:46.896	6	4	Singapore River
603	Fish To Port: A Fishery Port Experience	Join us on an early morning tour to Singapore's last fishery port located in Jurong where most of our commercial fishes are landed. This is where fishmongers and supermarkets get their seafood from. During this tour, you will get to see how fish are sorted and processed for sale. As your reward for getting up early, you will also be able to buy fish at wholesale prices, what a steal!  Expect big fishes, unique species and some surprises (we also can't predict exactly what we are going to find!) So come dive into the port with us and meet some of our friends while we are at it.  This tour covers the seafood supply chain in Singapore, port operations, as well as our beloved local fish species before ending off with a Q&A session with some fish merchants that we have become friends with.\nGenres: heritage, family-friendly\nCategory: General\nLanguage: English\nPrice: From $75	CULTURE	Singapore	1.3521	103.8198	2026-02-13 00:00:00	2026-07-01 00:00:00	https://www.sgculturepass.gov.sg/events/651978?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-04 07:10:33.024	2026-04-06 08:54:46.941	6	4	Bishan
256	Kumar Got Balls	Kumar Got Balls is a no-holds-barred extravaganza that tackles life, love, and the beautiful game with the sharp tongue and sharper heels that only Kumar can deliver. As the world goes football-crazy this June, Kumar asks the questions Singapore really wants answered: What the hell is half-ball, one-ball? How come your husband knows more about football statistics but cannot remember your anniversary? When will Singapore qualify for the World Cup?     From hawker centre debates to the uncle who thinks he's Jose Mourinho after two Tigers, Kumar and his squad of queens and dancers take the pitch in a glittering collision of sequins, satire, and sporting chaos. Andy's father should bet on this show - it's a sure win.     Backed by a dazzling ensemble of dancers, outrageous costumes, and production values that scream more extra than your mother-in-law, Kumar Got Balls is 90 minutes (plus injury time) of pure, unapologetic entertainment.     The only own goal here? Not getting tickets.  Acce	CULTURE	TOWER 1 (MARINA BAY SANDS SINGAPORE), 1 BAYFRONT AVENUE, Singapore 018971	1.28258336683978	103.860220223356	2026-06-25 00:00:00	2026-07-12 00:00:00	https://www.sgculturepass.gov.sg/events/kumar0726?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.639	2026-04-06 08:54:46.947	6	4	Downtown Core
273	Chicken Little 天降奇鸡	Life on the farm can be a scary place if you’re poor Chicken Little! Mercilessly teased by her brother and sister for her everyday fearfulness, Chicken Little’s afraid of absolutely everything - even the rain! So when one day she feels something fall on her head, she immediately fears the worst – the sky is falling! But when none of her family hears her plea, she sets about telling the only one who’ll listen to her – The King. Join Chicken Little on her quest to save her fellow farmyard animals on a journey where she’ll meet a whole host of quirky, vibrant much-loved characters, including Cocky Locky, Ducky Daddles and the brave Turkey Lurkey. But with the fearsome Foxy Loxy on the loose, can they make it to the King alive?\nGenres: theatre\nCategory: TBA\nLanguage: English, Mandarin\nPrice: From $32	CULTURE	CENTRAL PUBLIC LIBRARY, 100 VICTORIA STREET, Singapore 188064	1.29743229408405	103.854071363949	2026-07-22 00:00:00	2026-08-29 00:00:00	https://www.sgculturepass.gov.sg/events/chicken0826?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.663	2026-04-06 08:54:46.964	6	4	Museum
80	Kueh Magnet Making Workshop	Handbuild Your Own Mini Local Delights in Ceramic   Celebrate local heritage through clay in this hands-on session where you'll sculpt and decorate 6 ceramic magents shaped like beloved traditional kueh - from ang ku kueh, Tu Tu Kueh and more.  Using air dry clay and paint on the ceramic pieces, you'll create charming food inspired keepsakes that are both playful and functional. Magnets will be attached after the pieces are dry.   No experience needed, perfect for family events and bonding with your loved ones!\nGenres: heritage, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $46	CULTURE	LTC BUILDING C, 14 ARUMUGAM ROAD, Singapore 409959	1.32464978826302	103.891718626294	2025-09-01 00:00:00	2026-04-26 00:00:00	https://www.sgculturepass.gov.sg/events/lite_kuehmagnetworkshop2025?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.373	2026-04-06 08:54:46.72	6	4	Geylang
359	Voice of Melody	Harish Raghavendra’s Voice of Melody, is a Tamil Live Concert featuring Tamil melody film songs sung by popular Indian Playback Singer Harish Raghavendra himself and performed live in Singapore along Sharanya Srinivas (Playback Singer and Daughter of Singer Srinivas), Abrahaam Nithya Pandian (Vijay TV Super Singer Finalist), Pooja Prem (World Record Singer) and our local Singapore Talents with Mouna Raagam Murali’s Live Band from India.  Accessibility options: Wheelchair accessible\nGenres: music, family-friendly, senior-friendly, accessibility-friendly, couple-friendly\nCategory: General\nLanguage: Tamil\nAccessibility: Wheelchair accessible\nPrice: From $36	CULTURE	SCHOOL OF THE ARTS (SOTA), 1 ZUBIR SAID DRIVE, Singapore 227968	1.29936480411316	103.848687419363	2026-04-01 00:00:00	2026-05-09 00:00:00	https://www.sgculturepass.gov.sg/events/VOICEOFH?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-03 03:00:21.514	2026-04-06 08:54:46.765	6	4	Museum
597	Scaredy Kat Presents	Have you ever had a panic attack? They can cripple you on the spot. Meet Kathryn. She’s dealt with these attacks since she was a child. Desperate not to allow them to take over, she focuses on her favourite thing in life: making movies. A young aspiring stop-motion filmmaker with big ideas and even bigger dreams, she’s determined to make them all come true. Problem is, the figurines she’s building for her movie project keep falling apart—just like her confidence. A world-class overthinker, she’s a “scaredy Kat” who keeps the world at a distance in order to protect herself.  Until new schoolmate and neighbour Nadia comes into frame. Nadia is bold, artsy, and everything Kathryn is seemingly not. Together, they might just be able to make the film work—if only Kathryn can work up the courage to give this friendship a chance.  From the producers of 12 Going On 13 , Brainstorm and Third Man Syndrome , Scaredy Kat Presents is a big-hearted story about taking risks, making art, and learning to	CULTURE	Singapore	1.3521	103.8198	2026-05-21 00:00:00	2026-05-31 00:00:00	https://www.sgculturepass.gov.sg/events/kat0526?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-04 07:10:32.896	2026-04-06 08:54:46.852	6	4	Bishan
82	Travel Sketching Workshop: Capturing Singapore’s Heritage	Explore the charm of Singapore’s heritage landmarks through fun and easy to pick up step 1-2-3 ink and wash sketching at My Art Space: Singapore's most ambient waterfront studio set amidst greenery. In this indoor workshop, participants will work from curated photo references.Perfect for: Curious beginners, seniors, heritage lovers, or anyone seeking a relaxing creative day in good company.Duration: 5 hours.10-4pm(with an hour lunch break)Locations: My Art Space, Istana Park, 31 Orchard Road. Singapore238888Group Size: Up to 12 participants Studio materials set will be provided for your use during the workshop2B pencilWaterproof ink penPocket watercolour set and brushWasher, tissueWhat You’ll Learn:Mastery of pencil, ink and wash sketching techniques. How to observe, react, and interpret subjects with creative flair. Core skills in drawing, color theory, perspective, and spatial awareness. Art appreciation of master sketchers. The heritage stories behind our neighbourhoodsSpots are lim	CULTURE	31 ORCHARD ROAD, Singapore 238888	1.29924132080946	103.844021975499	2025-09-07 00:00:00	2026-04-28 00:00:00	https://www.sgculturepass.gov.sg/events/lite_travelsketchingworkshop01?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.376	2026-04-06 08:54:46.723	6	4	Museum
101	Kota Impian: Modern Women	Name of event: Kota Impian: Modern Women Date: Friday & Saturday, 1 & 2 May 2026 Time: 3:00 - 4:15pm, 8:00 - 9:15pm (Friday only) (75 mins with no intermission)  Venue: Auditorium, Malay Heritage Centre Price: $30 per person (Culture Pass eligible) Event Language: Malay with English Surtitles   In this original MHC commission, discover the untold stories of Singapore's pioneering Malay women who shaped our nation's identity after World War II. This powerful music-theatre production celebrates trailblazers like Che Zahara Binte Noor Mohamed, Haliza Mohd Som, Siput Sarawak, Saloma, and Zahrah Za'ba – remarkable women who stepped forward to rebuild and revitalise Singapore whilst redefining what it meant to be a modern woman then.    Starring actress Huda Ramdzan and featuring all-female ensemble Orked Malaya, Nur Hikmah Ali’s writing tells the tale of how these extraordinary figures overcame expectations and barriers to leave lasting legacies that continue to inspire today. Their contrib	CULTURE	ISTANA KAMPONG GLAM, 85 SULTAN GATE, Singapore 198501	1.30238549657531	103.859901864649	2026-05-01 00:00:00	2026-05-02 00:00:00	https://www.sgculturepass.gov.sg/events/9401545621725?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.403	2026-04-06 08:54:46.745	6	4	Rochor
177	Esplanade Presents | Flipside An Esplanade Commission Snakes and Ladders! By Dwayne Lau	Master the game of life, one roll at a time.  Come play a real-life game of Snakes and Ladders, live on stage with Singaporean actor Dwayne Lau. Part storytelling, part music and part game, this interactive show gives the audience just 90 minutes to get Dwayne to square 100—by rolling two giant dice on a larger-than-life game board.  When Dwayne lands on a square, anything can happen. He might tell a story, sing a song or reenact a moment in time that corresponds to the number indicated. Nothing is planned and everything is by chance. Just like life, Dwayne rolls with the punches and turns lemons into lemonade as he improvises his way across the board.  Join in and find out if Dwayne will shoot up the ladders to success or slide down the snakes to face obstacles. His fate rests entirely in the audience’s hands. With a supporting cast, live musicians and plenty of tricks up his sleeve, this musical-comedy is a heartwarming, hilarious and absolutely wild ride through the ups and downs of	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-05-29 00:00:00	2026-05-31 00:00:00	https://www.sgculturepass.gov.sg/events/ladders0526?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.523	2026-04-06 08:54:46.848	6	4	Singapore River
62	Mobile Photography & Visual Storytelling	This photography workshop takes the form of a guided photo walk, where participants explore Singapore’s streets through the lens of visual storytelling. Using mobile phones or cameras, participants are introduced to photography as an artistic and cultural practice that captures everyday life, architecture, and urban culture.  Led by experienced photography practitioners, the session combines live demonstrations with hands-on practice as participants walk through selected neighbourhoods. Along the route, trainers highlight photographic techniques such as composition, framing, leading lines, and use of natural light, while encouraging participants to observe details, people, and spaces that reflect the character and identity of the city.  Through guided prompts and real-time feedback, participants learn to create meaningful images that document their surroundings and personal perspectives. The workshop concludes with a sharing and reflection segment, where participants review selected ph	CULTURE	111 SOMERSET, 111 SOMERSET ROAD, Singapore 238164	1.30020625685959	103.837317132796	2026-03-30 00:00:00	2026-04-25 00:00:00	https://www.sgculturepass.gov.sg/events/lite_mobilephotographyapril26?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.347	2026-04-06 08:54:46.701	6	4	Orchard
258	Koi Fish Knife Painting Workshop	In this session, participants will learn to paint a koi fish artwork using acrylics and palette knives. The workshop covers key techniques such as colour mixing, layering, and using texture to suggest movement and form. With clear guidance and hands-on practice, participants will gain confidence in handling tools and materials while enjoying a relaxed and engaging painting experience.   This is a beginner-friendly guided session; no prior art experience is required! All workshop art materials will be provided.  Complimentary drinks available: packet drinks, bottled water, and instant tea or coffee.  About the Instructor Jae Tay is the founder of Artify Studio and a passionate educator with over 15 years of teaching experience. Since 2014, she has guided countless beginners through accessible and enjoyable art sessions focusing on soft guidance, creative exploration, and building confidence. Her warm, down-to-earth teaching style has cultivated a loyal community who value the studio's w	CULTURE	HOPE CHURCH SINGAPORE, 200 JALAN SULTAN, Singapore 199018	1.30397881313463	103.861554245252	2025-12-13 00:00:00	2026-07-16 00:00:00	https://www.sgculturepass.gov.sg/events/lite_koifishknife1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.642	2026-04-06 08:54:46.949	6	4	Rochor
601	SINGAPORE'S FINANCIAL HEART REVEALED: From Trading Post to Global Hub	Step into the beating heart of Singapore’s financial success! This walking tour reveals the remarkable journey from a colonial trading port to one of the world’s leading financial capitals.  Discover how strategic policies, visionary urban planning, world-class infrastructure, and a pro-business environment attracted global investments, family offices, fintech pioneers, and multinational corporations.  Hear the compelling stories behind historic banks, towering skyscrapers, and civic landmarks that embody Singapore’s resilience, innovation, and ambition. Learn how each site played a part in shaping a financial ecosystem renowned for stability, connectivity, and opportunities, a city where commerce, technology, and global finance converge.  Highlights Include: Raffles Landing Site & Singapore River: the birthplace of trade and commerce Fullerton Building & Battery Road: colonial banks and early financial foundations OCBC Centre & UOB Plaza: local institutions driving Singapore’s economi	CULTURE	TELOK AYER MRT STATION (DT18), 7 CROSS STREET, Singapore 048416	1.28206894769394	103.848648781083	2026-04-28 00:00:00	2026-06-29 00:00:00	https://www.sgculturepass.gov.sg/events/lite_singaporefinancialheart001?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-04 07:10:32.974	2026-04-06 08:54:46.909	6	4	Downtown Core
242	The Intan Tea Experience	Step into the captivating world of Peranakan culture at The Intan, an award-winning home museum founded by passionate Singaporean Alvin Yapp. Celebrated for its Best Museum and Best Tour Experience, The Intan offers a rare and immersive look into Singapore's rich cultural heritage. Discover a treasure trove of artifacts from the Peranakan community, a unique blend of Chinese and Malay traditions that flourished in the early 1800s. Explore the museum’s exclusive private collection, vibrant customs, intricate craftsmanship, and captivating stories come to life. Your journey culminates in a sampling of authentic Nyonya kuehs, personally hosted by Alvin Yapp. A prominent figure in the art world, Alvin is ranked among Blooloop’s Top 50 Museum Influencers and Tatler Asia’s Top 50 Art Collectors    Accessibility Options: Wheelchair accessible, Sign language interpretation\nGenres: heritage, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $64.2	CULTURE	69 JOO CHIAT TERRACE, Singapore 427231	1.31466132185251	103.901012704504	2025-09-05 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/574105?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.618	2026-04-06 08:54:46.931	6	4	Paya Lebar
249	SGCulture Pass: Peranakan Culture & Kebaya, The Crazy Rich Asians	Dive into the World of the Peranakans - The Crazy Rich Asians - with the SG Culture Pass! Embark on a captivating journey through Singapore's rich tapestry of cultures with the SG Culture Pass, granting you exclusive access to the enchanting Peranakan Mansion. Nestled next to the iconic colourful shophouses of Joo Chiat & Koon Seng Road, this heritage gem invites you to immerse yourself in the opulent world of the Babas and Nyonyas.  ✨ Experiential Highlights: Cultural Talk Begin your experience with an insightful cultural talk that unveils the unique lifestyle, social practices, and rich material culture of Singapore's Peranakan Chinese community. Led by knowledgeable docents, the session takes you through centuries-old traditions born off a seamless blend of Chinese, Malay, and European influences.  ✨Guided Museum Tour Step into the Mansion and explore her lavish rooms - Reception Hall, Tok Panjang Dining Hall, Ancestral Hall, Wedding Chamber, Dressing Room, Outdoor Balcony - filled 	CULTURE	283 JOO CHIAT ROAD, Singapore 427537	1.31010196968724	103.902111041008	2025-09-01 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/lite_peranakanculturekebaya1928?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.629	2026-04-06 08:54:46.938	6	4	Marine Parade
108	Bravery Through Toys: Remembering the Battle of Singapore	Relive one of Singapore's most defining moments - the Battle of Singapore on 15 February 1942 through the lens of vintage toys that tell powerful stories of courage, propaganda, and resilience. At the heart of this guided tour is a rare highlight from the Museum's Second World War collection: collectable figurines of Sikh soldiers who served valiantly as part of the Allied Defence Forces. These miniature representations honour their bravery and vital contribution to defending Singapore during the battle, offering visitors a unique and thought-provoking perspective on wartime history. Beyond the Battle of Singapore, the tour explores how toys were used across nations to normalise war, encourage war efforts, and celebrate military achievements among both the Allied Forces (Britain, France, USSR & USA) and Axis Powers (Germany, Italy & Japan).   Visitors will encounter propaganda toys, iconic war heroes, and detailed models of fighter planes and battleships that reveal the cultural and hi	CULTURE	MINT MUSEUM OF TOYS, 26 SEAH STREET, Singapore 188382	1.29632393767871	103.854637087614	2026-02-04 00:00:00	2026-05-04 00:00:00	https://www.sgculturepass.gov.sg/events/316470?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.414	2026-04-06 08:54:46.754	6	4	Museum
68	SOS Spice Blending Workshop	SOS Spice Blending WorkshopExperience blending your own spice mix in this unique heritage workshop! 15 minutes - Learn the history of spices in Singapore, the 10 popular spices from the East and West20 minutes - Tasting different spices and telling the difference between the grades and quality of spices20 minutes - Blending your own spice - Equipped with a variety of spices, create a bottle of your own spice as you learn about the 5 tastes and profile your own bespoke bottle of spices5 minutes - Learning Debrief​Conducted on Mondays and Fridays for 1 hour from 9am-10am$39 per pax​\nGenres: heritage, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $39	CULTURE	334 KRETA AYER ROAD, Singapore 080334	1.28160641229699	103.84233592597	2025-09-01 00:00:00	2026-06-21 00:00:00	https://www.sgculturepass.gov.sg/events/lite_spiceblendingworkshop01?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.355	2026-04-06 08:54:46.889	6	4	Outram
218	DJ Workshop with Ministry of DJs - Pro DJ School	This introductory DJ workshop is designed to give participants a hands-on experience with the fundamentals of DJing. Over the span of 60 minutes, attendees will be introduced to essential DJ equipment, basic mixing techniques and track transitions using industry-standard DJ software and equipment, including the CDJ-3000/CDJ-3000X and DJM-A9 setups used by top-tier DJs on the international stage. The session includes a live demonstration followed by guided, hands-on practice, allowing participants to experience cueing, beatmatching, and mixing firsthand. Ideal for schools, community groups, or corporate events, this workshop is fun, interactive, and tailored for beginners with no prior experience required. A total of 10 Participants will be organised into two small groups of five, each guided by a dedicated instructor to ensure focused attention and effective learning.\nGenres: music\nCategory: General\nLanguage: English\nPrice: From $100	CULTURE	CLAYMORE PLAZA, 6 CLAYMORE HILL, Singapore 229571	1.30681455140449	103.83161179273	2025-09-20 00:00:00	2026-06-27 00:00:00	https://www.sgculturepass.gov.sg/events/lite_djworkshopmodjs1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.584	2026-04-06 08:54:46.9	6	4	Orchard
257	Marina Night Walk Tour & River Cruise Experience with Dinner	Iconic Singapore River Cruise Enjoy a relaxing 40–45 minute ride on a historic bumboat with scenic views of Boat Quay, Parliament House, the Fullerton Hotel, Cavenagh Bridge, and Merlion Park. Live commentary shares insights into the Singapore River’s history and transformation  Waterfront Dining Experience Enjoy dinner at a charming riverside restaurant while soaking in Singapore’s vibrant waterfront atmosphere. This experience combines local cuisine, heritage, and modern lifestyle  Marina Night Walking Tour Discover iconic landmarks illuminated at night, including the Statue of Sir Stamford Raffles, Victoria Theatre, Merlion Park, and the Marina Bay skyline. Capture stunning night views while exploring Singapore’s blend of history and modern architecture  Accessibility Options: Wheelchair accessible\nGenres: heritage, family-friendly, senior-friendly, accessibility-friendly\nCategory: General\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $95	CULTURE	CLARKE QUAY MRT STATION, 10 EU TONG SEN STREET, Singapore 059815	1.28745211415803	103.846119192727	2026-01-08 00:00:00	2026-07-12 00:00:00	https://www.sgculturepass.gov.sg/events/634273?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.64	2026-04-06 08:54:46.948	6	4	Singapore River
611	Brain, Behavior, & Mind 2026 Spring Conference	This is the19th year of this event, which was formerly known as the Amygdala, Stress, and PTSD Conference	CULTURE	Online	1.3521	103.8198	2026-04-21 13:00:00	2026-04-21 20:15:00	https://www.eventbrite.com/e/brain-behavior-mind-2026-spring-conference-tickets-1976738810996	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:18.676	2026-04-06 07:36:42.552	6	5	Bishan
115	温情治愈系喜剧《我是你爸爸》(I Am Your Father)	他是一个特别的父亲，也是一个平凡的父亲。原来，天下的父爱，都一样……本地原创喜剧《我是你爸爸》，一部让你笑着流泪的温情之作。从小，父亲那些离奇的亲身经历，就让女儿深深着迷。可当她渐渐长大，却发现这一切不过是父亲编织的美丽童话。女儿试图探寻父亲真实的过往，却始终得不到回应。直到一场意外发生，层层悬疑被揭开，她才终于走进了父亲的内心世界……《我是你爸爸》自2018年首演以来，口碑载道。它以极具创新的舞台手法和出人意料的剧情走向，将喜剧与温情玩出了新高度。这不仅是一个故事，更是一份关于父爱的终极解码。  Accessibility options: Wheelchair accessible, Closed or live captioning\nGenres: theatre, family-friendly, senior-friendly, accessibility-friendly, couple-friendly\nCategory: TBA\nLanguage: English\nAccessibility: Wheelchair accessible, Closed or live captioning\nPrice: From $28	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-05-08 00:00:00	2026-05-09 00:00:00	https://www.sgculturepass.gov.sg/events/father0526?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.426	2026-04-06 08:54:46.763	6	4	Singapore River
263	Mountainscape Knife Painting Workshop	This session guides participants through the process of painting mountain landscapes using palette knives and acrylics. Participants will learn how to build depth and texture through layering, blending, and directional strokes. While the workshop is suitable for beginners, it offers structured guidance to help participants develop painting techniques and express their creativity confidently.  This is a beginner-friendly guided session; no prior art experience is required! All workshop art materials will be provided.  Complimentary drinks available: packet drinks, bottled water, and instant tea or coffee.  About the Instructor Jae Tay is the founder of Artify Studio and a passionate educator with over 15 years of teaching experience. Since 2014, she has guided countless beginners through accessible and enjoyable art sessions focusing on soft guidance, creative exploration, and building confidence. Her warm, down-to-earth teaching style has cultivated a loyal community who value the stud	CULTURE	HOPE CHURCH SINGAPORE, 200 JALAN SULTAN, Singapore 199018	1.30397881313463	103.861554245252	2025-12-06 00:00:00	2026-07-25 00:00:00	https://www.sgculturepass.gov.sg/events/lite_mountainscape1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.649	2026-04-06 08:54:46.955	6	4	Rochor
280	Heritage in Hand: Make Your Own Five Stones & Pouch	Discover a hands-on workshop where craft, play, and heritage come together as participants sew their own set of Five Stones, a traditional children’s game enjoyed across generations in Singapore. Guided by a friendly craft mentor, participants will learn beginner-friendly sewing techniques to create five fabric stones and a drawstring pouch while exploring the story behind this beloved childhood pastime and its place in Singapore’s everyday heritage. Each participant is welcome to bring one child, family member, or friend to collaborate on a single set at no additional cost, and will leave with a handmade game set, new sewing skills, and a deeper appreciation for Singapore’s living traditions\nGenres: heritage, family-friendly, senior-friendly, couple-friendly\nCategory: General\nLanguage: English\nPrice: From $88	CULTURE	BINJAI PARK, 7A BINJAI PARK, Singapore 589821	1.33586387325299	103.786665379007	2026-03-23 00:00:00	2026-09-13 00:00:00	https://www.sgculturepass.gov.sg/events/668048?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.674	2026-04-06 08:54:46.972	6	4	Bukit Timah
37	Travel Sketching with Water-Soluble Colour Pencils	Pack light. Sketch freely. Capture the world in colour.  Ever wished to sketch on the go without messy paints or heavy gear? This 3-hour workshop introduces you to the expressive world of water-soluble colour pencils, a travel sketcher’s best companion. With just a few pencils, a brush, and a sketchbook, you can create lively, watercolour-like sketches anywhere — from a market corner to a mountain café.   Perfect for: all level and anyone seeking a relaxing creative day in good company.\nGenres: visualArts, family-friendly, senior-friendly, couple-friendly\nCategory: TBA\nLanguage: English\nPrice: From $90	CULTURE	31 ORCHARD ROAD, Singapore 238888	1.29924132080946	103.844021975499	2026-03-27 00:00:00	2026-04-17 00:00:00	https://www.sgculturepass.gov.sg/events/lite_colourpencils01?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.311	2026-04-06 08:54:46.664	6	4	Museum
60	Hokkien Legacy Walk: A Cultural Experience	This workshop is a three-part cultural exerience that offers a meaningful introduction to Hokkien heritage.  We begin with the Traditional Hokkien Popiah Workshop, where participants learn the story behind popiah, a beloved Hokkien snack, and watch a live popiah-rolling demonstration. Light tasting available. This is followed by a Hokkien Puppet Demonstration & Storytelling session, featuring classic puppetry performances that bring Hokkien folktales to life. The experience concludes with a Hokkien Song and Gentle Movement session, where participants can sing along to a familiar Hokkien tune and take part in simple, low-impact movements for a fun and relaxing group activity.\nGenres: heritage, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $40	CULTURE	168 TELOK AYER STREET, Singapore 068619	1.28084152106543	103.847432984024	2026-04-18 00:00:00	2026-04-25 00:00:00	https://www.sgculturepass.gov.sg/events/650693?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.344	2026-04-06 08:54:46.699	6	4	Downtown Core
284	Mid-Autumn Festival Learning Painting Workshop	Celebrate the warmth and charm of the Mid-Autumn Festival in this 1.5-hour hands-on painting workshop, where participants will be guided step-by-step to paint colourful and festive lantern artworks. Drawing inspiration from traditional Mid-Autumn lanterns, glowing moonlight, and festive patterns, participants will learn how to design and bring their lantern paintings to life.  Throughout the session, basic drawing and colouring will be introduced. All art materials are fully provided, making the workshop suitable for beginners and those with prior art experience. Each participant will complete and take home their finished lantern painting as a meaningful keepsake of the Mid-Autumn Festival.  Accessibility Options: Wheelchair accessible\nGenres: heritage, visualArts, family-friendly, senior-friendly, accessibility-friendly\nCategory: TBA\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $70	CULTURE	10 PENANG ROAD, Singapore 238469	1.2984518938474	103.846112389731	2026-09-03 00:00:00	2026-09-24 00:00:00	https://www.sgculturepass.gov.sg/events/lite_lanternpainting09?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.681	2026-04-06 08:54:46.976	6	4	Museum
837	Desarrollá tu propio liderazgo para liderar equipos que logran resultados	Curso Universitario: Certificado por la Universidad Abierta Interamericana.	CULTURE	Online	1.3521	103.8198	2026-04-29 23:00:00	2027-04-05 02:49:08.998	https://www.eventbrite.com/e/desarrolla-tu-propio-liderazgo-para-liderar-equipos-que-logran-resultados-tickets-1979111322241	CANCELLED	GOVERNMENT_API	2026-04-05 02:49:08.998	2026-04-06 09:34:55.745	6	5	Bishan
835	Royal Albatross Dog-Friendly Sunset Dinner Cruise | Singapore	Sail into sunset with your dog on Singapore’s only dog-friendly luxury dinner cruise.	CULTURE	8 Sentosa Gateway, Singapore, 098269, Singapore	1.25498909397858	103.82028484165	2026-04-19 10:00:00	2026-04-19 12:30:00	https://www.eventbrite.sg/e/royal-albatross-dog-friendly-sunset-dinner-cruise-singapore-tickets-1983230963198	CANCELLED	GOVERNMENT_API	2026-04-05 02:46:57.801	2026-04-05 12:29:37.608	6	5	Straits View
248	Art of Stroke: An Introduction to Traditional Chinese Calligraphy	Begin Your Journey: Dive into the world of traditional Chinese calligraphy, where each stroke reflects patience and focus. This ancient art form offers a unique opportunity towards personal transformation, encouraging you to cultivate mindfulness and dedication.  Learn the Ancient Techniques: Join us for a hands-on workshop that will guide you through the intricate process of calligraphy writing. You'll start with the fundamentals, learning how to hold the brush and mastering essential techniques to beautifully express the written word.  Wisdom of the Grandmasters: Our program is enriched by the teachings of revered Grandmasters of Chinese calligraphy, seamlessly connecting centuries of wisdom to contemporary practice. Discover time-honored methods that form the backbone of this exquisite art, allowing you to learn from the principles that have shaped calligraphy across generations.  For All Skill Levels: Whether you're a complete novice or have minimal experience, this workshop is des	CULTURE	SAINT VINCENT HOME, 261 WATERLOO STREET, Singapore 180261	1.29878752559509	103.851967011645	2025-09-01 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/561220?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.627	2026-04-06 08:54:46.937	6	4	Museum
849	Let's Meditate Singapore: Free On-line Guided -Energy Awakening Meditation	Singapore Beginners' energy awakening. Quickly get into the deep meditation zone and experience its miracles. Complete meditation journey	CULTURE	Link Displayed and Emailed Upon Signup, Check Email for Link and more, Singapore, Singapore 118547, Singapore	1.27615194636454	103.793085114165	2025-12-20 23:45:00	2029-12-02 12:45:00	https://www.eventbrite.com.au/e/lets-meditate-singapore-free-on-line-guided-energy-awakening-meditation-tickets-1977161299671?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-05 04:06:36.281	2026-04-05 12:29:37.61	6	5	Queenstown
846	Let's Meditate Singapore: Free On-line Guided -Energy Awakening Meditation	Singapore Beginners' energy awakening. Quickly get into the deep meditation zone and experience its miracles. Complete meditation journey	CULTURE	Link Displayed and Emailed Upon Signup, Check Email for Link and more, Singapore, Singapore 118547, Singapore	1.27615194636454	103.793085114165	2026-04-05 00:45:00	2026-04-05 01:45:00	https://www.eventbrite.com.au/e/lets-meditate-singapore-free-on-line-guided-energy-awakening-meditation-tickets-1977161564463	CANCELLED	GOVERNMENT_API	2026-04-05 04:06:36.188	2026-04-05 12:29:37.611	6	5	Queenstown
848	Bishan - Bidadari Park Walk	17 Bishan Place\nDate: Sun Apr 05 2026\nTime: 08:00 am\nVenue: Bishan MRT Station (CC15)SingaporeSunday, Apr 5 from 5 pm to 8:30 pm	CULTURE	Bishan MRT Station (CC15)SingaporeSunday, Apr 5 from 5 pm to 8:30 pm	1.3521	103.8198	2026-04-05 00:00:00	2027-04-05 04:06:36.195	https://www.eventbrite.sg/e/bishan-bidadari-park-walk-tickets-1985516649748	CANCELLED	GOVERNMENT_API	2026-04-05 04:06:36.196	2026-04-05 12:29:37.609	6	5	Bishan
836	Almost full	Join us in person to celebrate 29 years of faith and song at MSM’s Anniversary Thanksgiving Service!	CULTURE	496 Upper Bukit Timah Road, John Wesley Centre, Level B2, Singapore, 678099, Singapore	1.3619036065587	103.767936365708	2026-04-25 09:30:00	2026-04-25 11:30:00	https://www.eventbrite.sg/e/a-faith-to-sing-always-msms-29th-anniversary-thanksgiving-service-tickets-1982420391757?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-05 02:46:57.859	2026-04-06 09:34:55.745	6	5	Bukit Panjang
847	Piano Course for Children (Age 6 - 8) @ Hougang	Date: Sun Apr 05 2026\nTime: 08:00 am\nVenue: Yamaha (Music School) - HougangSingaporeMultiple dates	CULTURE	Yamaha (Music School) - HougangSingaporeMultiple dates	1.3521	103.8198	2026-04-05 00:00:00	2027-04-05 04:06:36.192	https://www.eventbrite.sg/e/piano-course-for-children-age-6-8-hougang-tickets-1986506227602	CANCELLED	GOVERNMENT_API	2026-04-05 04:06:36.193	2026-04-05 12:29:37.609	6	5	Bishan
850	Piano Course for Children (Age 6 - 8) @ Hougang	202 Hougang Street 21\nVenue: Yamaha (Music School) - HougangSingaporeMultiple dates\nPrice: Check ticket price on event	CULTURE	Yamaha (Music School) - HougangSingaporeMultiple dates	1.3521	103.8198	2026-04-05 04:06:36.283	2027-04-05 04:06:36.283	https://www.eventbrite.sg/e/piano-course-for-children-age-6-8-hougang-tickets-600086072597?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-05 04:06:36.283	2026-04-05 12:29:37.609	6	5	Bishan
46	NOVA – A Sigma Youth Programme Performance	NOVA is a contemporary dance showcase where young dancers reveal the worlds they carry within.  Developed through a year of training in the Sigma Youth Programme, this performance invites audiences into a shifting landscape of movement, curiosity, and discovery. Each dancer brings their own quirks, questions, and creative instincts into the studio, allowing individuality to surface and interact.  As these worlds meet — sometimes gently, sometimes unexpectedly — new patterns emerge. NOVA celebrates the brilliance of youth, the courage to explore the unknown, and the beauty of many voices coming together in motion.  Beyond the performance, NOVA reflects a learning journey where dancers are encouraged to develop their artistic voice, explore their curiosities, and discover new possibilities in movement. The programme supports young dancers seeking a deeper and more meaningful dance practice — one that values individuality, collaboration, and creative exploration.  Choreographed by: Hong G	CULTURE	10 RAEBURN PARK, Singapore 088702	1.27401870346014	103.834119351291	2026-04-18 00:00:00	2026-04-19 00:00:00	https://www.sgculturepass.gov.sg/events/NOVA2026?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.324	2026-04-06 08:54:46.678	6	4	Outram
51	Roll with History: A Popiah Journey Through Joo Chiat [General]	Step into the world of popiah — Singapore’s most beloved spring roll! Join this immersive experience at Kway Guan Huat Joo Chiat Popiah, the birthplace of traditional popiah skin-making since 1938. In this 1-hour interactive workshop, participants will:    Watch a live demonstration of hand-spun popiah skin-making — a rare craft passed down through generations.    Learn about Joo Chiat’s Peranakan roots and how food weaves together culture and community.   ‍   Roll your own popiah using authentic, Halal-certified ingredients in a hands-on experience.    Explore vintage tools and stories from Singapore’s hawker heritage. Whether you’re a foodie, tourist, or family looking for something meaningful and fun, Roll with History offers a delicious journey through Singapore’s living food culture.\nGenres: heritage, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $27	CULTURE	95 JOO CHIAT ROAD, Singapore 427389	1.31403248269489	103.899303894825	2025-12-07 00:00:00	2026-04-22 00:00:00	https://www.sgculturepass.gov.sg/events/lite_joochiatpopiah25?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.332	2026-04-06 08:54:46.685	6	4	Paya Lebar
285	Clay Relief Canvas Painting Workshop : Singapores Mosaic Playgrounds - A Heritage Journey	CLAY RELIEF CANVAS PAINTING WORKSHOP Singapore’s Mosaic Playgrounds – A Heritage Journey  WORKSHOP OVERVIEW Singapore’s iconic mosaic playgrounds, designed in the 1970s-80s by pioneers like Khor Ean Ghee, are more than childhood landmarks—they reflect the nation’s culture and creativity. In this workshop, participants will transform these beloved playgrounds into vibrant clay relief canvas paintings, celebrating how playground design has shaped Singapore’s social and cultural fabric.  WORKSHOP DETAILS  Duration: 3 hours (10:00 AM – 1:00 PM / 2:00 PM – 5:00 PM; select slot upon booking)  Venue: THEARTHAUS - #02-09 Katong Square  Class Size: Max 5 participants per session (personalized guidance)  Target Audience  Ages 10 and above (family and intergenerational sessions encouraged)  Singapore residents, heritage enthusiasts, and art lovers  Materials Provided  30cm x 40cm canvas  Air-dry clay, acrylic paint sets (heritage color palette), sculpting tools  Reference guides of classic playgr	CULTURE	HOTEL INDIGO SINGAPORE KATONG, 86 EAST COAST ROAD, Singapore 428788	1.3051475444886	103.904358869276	2026-03-04 00:00:00	2026-09-26 00:00:00	https://www.sgculturepass.gov.sg/events/lite_thearthaus2?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.683	2026-04-06 08:54:46.977	6	4	Marine Parade
118	AFLAME 《琴火》	Fire marks the birth of civilisation and the forging of the human spirit.It kindles hope even as it brings destruction; it signals an end yet also becomes the path toward renewal.  AFLAME, part of Ding Yi Music Company’s Chamber Classics series, is jointly curated by Concertmaster Fred Chan Hong Wei and yangqin soloist Tan Jie Qing. The concert also features Czech cimbalom virtuoso Matěj Číp, sparking a cross-cultural exploration of sound through the lens of “fire”.  At the heart of the concert is Chinese chamber music, bringing the yangqin into conversation with the Central European cimbalom. Although they come from different musical traditions, both instruments share the same struck-string heritage. Their bright, percussive tones and bursts of energy echo the many qualities of fire — sometimes gentle and glowing, sometimes intense and blazing.  AFLAME explores how sound can spark, grow, and transform. As these instruments and musical traditions meet, the concert invites audiences to 	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-05-10 00:00:00	2026-05-10 00:00:00	https://www.sgculturepass.gov.sg/events/aflame0526?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.432	2026-04-06 08:54:46.767	6	4	Singapore River
816	Washington Crossing the Delaware / The Crossing - Film History Livestream	Washington Crossing the Delaware / The Crossing - Film History Livestream. Hosted by Robert Kelleman - Washington, DC History & Culture	CULTURE	Online	1.3521	103.8198	2026-04-12 00:00:00	2026-04-12 02:30:00	https://www.eventbrite.com/e/washington-crossing-the-delaware-the-crossing-film-history-livestream-tickets-1288476210029	CANCELLED	GOVERNMENT_API	2026-04-05 01:46:01.106	2026-04-05 15:03:01.271	6	5	Bishan
820	Sunday Funfit Class	Pound Fitness is a unique workout program that combines drumming with high-intensity interval trainings.	CULTURE	269A, New Bridge Road, Singapore, 088747, Singapore	1.28246128643168	103.842295156634	2026-04-05 07:00:00	2026-04-05 08:00:00	https://www.eventbrite.com/e/sunday-funfit-class-tickets-1978378369961	CANCELLED	GOVERNMENT_API	2026-04-05 01:46:01.129	2026-04-05 12:29:37.614	6	5	Outram
819	Coding School for Kids Near Me: Lego Robotics Trial Classes (Ages 4 -12)	Lego Robotics Trial Classes – Beginner-friendly coding and robotics classes for kids aged 4 –12	CULTURE	Online	1.3521	103.8198	2026-04-04 00:00:00	2027-04-05 01:46:01.119	https://www.eventbrite.sg/e/coding-school-for-kids-near-me-lego-robotics-trial-classes-ages-4-12-tickets-1983665702515	CANCELLED	GOVERNMENT_API	2026-04-05 01:46:01.12	2026-04-05 12:29:37.614	6	5	Bishan
824	All That Jazz at The Lobby Lounge	80 Middle Road\nVenue: The Lobby Lounge, Frasers House, a Luxury Collection Hotel, SingaporeSingaporeMultiple dates\nPrice: From SGD 38.00	CULTURE	The Lobby Lounge, Frasers House, a Luxury Collection Hotel, SingaporeSingaporeMultiple dates	1.3521	103.8198	2026-04-05 01:46:01.183	2027-04-05 01:46:01.183	https://www.eventbrite.sg/e/all-that-jazz-at-the-lobby-lounge-tickets-1985116220052?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-05 01:46:01.184	2026-04-05 12:29:37.616	6	5	Bishan
823	New South Wales Farmer’s Market	Get ready to explore the vibrant flavours of New South Wales at the Little Farms Farmers’ Market!	CULTURE	1 Maju Avenue, #01-12 to 19, Singapore, 556679, Singapore	1.36511490572797	103.865159501442	2026-04-18 02:00:00	2026-04-18 07:00:00	https://www.eventbrite.sg/e/new-south-wales-farmers-market-tickets-1985486183623	CANCELLED	GOVERNMENT_API	2026-04-05 01:46:01.149	2026-04-06 07:36:42.565	6	5	Serangoon
821	A Guided Journey to Higher Inner States	37 Jalan Pemimpin\nDate: Sun Apr 05 2026\nTime: 08:00 am\nVenue: MAPEXSingaporeMultiple dates	CULTURE	MAPEXSingaporeMultiple dates	1.3521	103.8198	2026-04-05 00:00:00	2027-04-05 01:46:01.13	https://www.eventbrite.com/e/a-guided-journey-to-higher-inner-states-tickets-1984100885158	CANCELLED	GOVERNMENT_API	2026-04-05 01:46:01.131	2026-04-05 12:29:37.615	6	5	Bishan
24	CLAYLAH! A Tribute to Singapore's Favourite Foods	Step into CLAYLAH! A Tribute to Singapore’s Favourite Foods, a cheerful hands-on workshop where local flavours meet creative fun. Located in the heart of Singapore, this experience invites you to recreate iconic hawker dishes as charming clay miniatures, guided step-by-step by friendly, experienced instructors. No prior art skills are needed—just bring your curiosity and love for local food culture.  From sculpting and shaping to colouring and fine detailing, you’ll learn the basics of clay-making while celebrating Singapore’s rich food heritage. It’s a relaxed, nostalgic activity that’s perfect for families, friends, and craft lovers of all ages. Best of all, you’ll walk away with a handcrafted keepsake that captures the spirit of Singapore’s beloved hawker scene.\nGenres: visualArts, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $27.5	CULTURE	264 WATERLOO STREET, Singapore 180264	1.29900941828595	103.852284903161	2026-01-15 00:00:00	2026-04-12 00:00:00	https://www.sgculturepass.gov.sg/events/pnvb0rvck?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.293	2026-04-06 08:54:46.643	6	4	Museum
69	Anyaman Warna: Creating a Community Batik	Name of event: Anyaman Warna: Creating a Community Batik  Date: Sunday, 26 April 2026 Time: 11:00am - 12:30pm (approximately 90 mins) Venue: Gelam Room, Malay Heritage Centre Price: $40 per parent-child pair (Culture Pass eligible), suitable for children aged 5 and up   Discover traditional textile-making techniques in this hands-on family workshop that celebrates creativity and cultural expression with an introduction to batik painting and canting techniques.    Guided by experienced facilitators, families will also explore colours and motifs whilst contributing to a community fabric. Bond through cultural discovery as you uncover the stories behind traditional Malay patterns and designs. This workshop is perfect for first-time and experienced artists as they create lasting memories through shared artistic and heritage exploration.\nGenres: heritage\nCategory: Advisory\nLanguage: English\nPrice: From $40	CULTURE	ISTANA KAMPONG GLAM, 85 SULTAN GATE, Singapore 198501	1.30238549657531	103.859901864649	2026-04-26 00:00:00	2026-04-26 00:00:00	https://www.sgculturepass.gov.sg/events/9401483428061?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.357	2026-04-06 08:54:46.711	6	4	Rochor
464	Cellography Presents: Finding Okaasan - Music of Joe Hisaishi with Original Animation	“Fireflies hold memories… When you hold a firefly, you do not see the past; you feel how the past was remembered…”When a constellation of glowing fireflies leads a young girl to a mysterious firefly keeper in the woods, a spark of hope is ignited. What follows is a heartfelt and determined journey to find her mother—and uncover the answers she has carried within her all her life—guided by love and courage.  In an enchanting evening where music and storytelling come alive, Cellography, Singapore’s first cello pop orchestra, celebrates the beloved melodies of Joe Hisaishi, featuring music from Spirited Away, My Neighbour Totoro and Princess Mononoke. Arranged by local educator and composer Mr. Hughes Chong, these iconic themes are reimagined for cello orchestra and brought to life with original visuals and animations—creating a magical, immersive concert experience for audiences of all ages.  Programme: One Summer’s Day from Spirited Away Promise of the World from Howl’s Moving Castle Pa	CULTURE	GATEWAY THEATRE, 3615 JALAN BUKIT MERAH, Singapore 159461	1.28397485059772	103.816599258534	2026-07-18 00:00:00	2026-07-18 00:00:00	https://www.sgculturepass.gov.sg/events/cello0726?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-03 03:00:21.803	2026-04-06 08:54:46.951	6	4	Bukit Merah
596	Original Comic Art Exhibition @ GAME Fest	Discover the creativity behind comic storytelling at the Original Comic Art Exhibition. The showcase features original comic pages, sketches, concept art, and illustrations by Singapore comic artists, giving visitors a rare look at how comics are created.  What to expect:    Original Comic Artwork – View hand-drawn pages and illustrations by local artists  ✏ Live Illustration Sessions – Watch artists bring characters and stories to life    ‍   Meet the Artists – Hear about their inspirations and creative journeys     Celebrating Singapore Comic Culture – A showcase of local comic talent     Access to GAME Fest 2026 - A vibrant pop-culture festival celebrating gaming, anime, comics, esports, and creator culture, bringing together fans, artists, and creators from across Southeast Asia. Expect competitions, exhibitions, community activities, and exciting fan experiences over three days.  Enjoy exclusive perks, collectibles, and express access to the Original Comic Art Exhibition. Choose t	CULTURE	SUNTEC CITY MALL, 1 RAFFLES BOULEVARD, Singapore 039593	1.29350132535558	103.857307495824	2026-05-29 00:00:00	2026-05-31 00:00:00	https://www.sgculturepass.gov.sg/events/OCAE2026?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-04 07:10:32.892	2026-04-06 08:54:46.849	6	4	Rochor
191	National Gallery Watercolour Workshop	About the WorkshopThis guided session introduces participants to foundational watercolour techniques through the study of architecture of the National Gallery building. Participants will practise observation, pencil sketching, and brushwork to explore form, light, and composition. With step-by-step guidance, the workshop helps participants build confidence in translating real-life spaces into expressive watercolour artworks, while encouraging an appreciation for visual storytelling through art.This is a beginner-friendly guided session; no prior art experience is required! All workshop art materials will be provided.Complimentary drinks are available at our studio: packet drinks, bottled water, and instant tea or coffee.About the InstructorKanchan Mehendale is a Singapore-based contemporary artist with over 15 years of painting experience, working primarily in acrylics, oils, and watercolours. Her work spans a wide range of styles and subjects, and her pieces are collected internationa	CULTURE	HOPE CHURCH SINGAPORE, 200 JALAN SULTAN, Singapore 199018	1.30397881313463	103.861554245252	2025-10-26 00:00:00	2026-06-05 00:00:00	https://www.sgculturepass.gov.sg/events/lite_nationalgallerywatercolour1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.544	2026-04-06 08:54:46.868	6	4	Rochor
151	Last Rites by Liu Xiaoyi (SG)	Bringing together five venerable performance artists from diverse Asian cultures, Last Rites is a brand new, cross-cultural and cross-disciplinary theatrical experience that confronts profound themes of endings and legacy.  At its core lies a soul-searching question: “If you could envision your last performance, what would it look like?” Through in-depth interviews with these five living artistic bodies – whose average age is 74 – the piece avoids a direct depiction of death. Instead, it traces back to their original callings, the courage they found in the face of challenges and their personal understanding of art, life and immortality.  Their narratives weave together a powerful life-tapestry of perseverance, conviction and heritage: from Yang Shi Bin’s profound bond with his mentor, Kuo Pao Kun, Jung Dong-hwan's commitment to treating every show as the last one, Nam Geung-ho's radical street performance and arrest, Kanji Shimizu’s visceral contemplation of life and death through Noh,	CULTURE	SCHOOL OF THE ARTS (SOTA), 1 ZUBIR SAID DRIVE, Singapore 227968	1.29936480411316	103.848687419363	2026-05-22 00:00:00	2026-05-23 00:00:00	https://www.sgculturepass.gov.sg/events/SIFA2606?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.485	2026-04-06 08:54:46.812	6	4	Museum
162	AFCC 2026: 4-Day Festival Talk Pass	AFCC 2026 embraces the theme of “The Worlds We Make.”  Children's literature is more vital than ever–both a mirror and a map, reflecting our diverse realities while guiding young readers to find their place in a fast-changing world, and empowering them to create the future they want. The landscape of literature is shifting, expanding to new voices and adapting to new technologies. The Worlds We Make invites us to investigate how stories can be powerful drivers of action, and our role as creators of children’s content in the futures we build, the communities we imagine, and the changes we hope to make.   The programmes for AFCC 2026 will include spotlights on fantasy and science fiction, exploring new worlds via fiction as well as translation and multi-genre work, as well as empowering children to become agents of change in our own world.  The AFCC Festival Talk Pass and selected workshop tickets are eligible for Culture Pass.  Accessibility options: Wheelchair accessible\nGenres: litera	CULTURE	CENTRAL PUBLIC LIBRARY, 100 VICTORIA STREET, Singapore 188064	1.29743229408405	103.854071363949	2026-05-21 00:00:00	2026-05-24 00:00:00	https://www.sgculturepass.gov.sg/events/AFCC26P1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.502	2026-04-06 08:54:46.828	6	4	Museum
246	Introduction to Relief Printmaking	In this 2-hour rubber stamp carving workshop, participants will explore the basics of relief printmaking through designing, carving, and printing their own custom rubber stamps. The session begins with a short introduction to stamp design, followed by a hands-on sketching and transfer activity. Participants will then learn carving techniques using lino tools and soft rubber blocks, guided step-by-step by an experienced instructor. After testing their stamps on paper, they’ll print their final designs onto a canvas tote bag. Time will be given for participants to exchange stamps with each other, encouraging collaborative creativity and team bonding.\nGenres: visualArts, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $60	CULTURE	YO:HA @ PEARL'S HILL, 201 PEARL'S HILL TERRACE, Singapore 168977	1.28482093559587	103.840993750269	2025-09-02 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/555810?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.624	2026-04-06 08:54:46.935	6	4	Outram
262	Broderie Anglaise Workshop - Cutwork & Cords	Have you ever wondered how those delicate cut-outs in summer dresses or kebayas are made, or wished you could turn a tiny hole in your blouse into something beautiful instead of hiding it? Broderie Anglaise lets you do exactly that—transforming fabric with graceful, lacy openings and stitched details. In these Broderie Anglaise workshops, textile artist Agatha “Agy” Lee shares how this heritage technique continues to live on in her art practice. Drawing from her own artwork, she introduces Broderie Anglaise as both a functional and expressive stitch language.  Explore more complex Broderie Anglaise techniques through Cutwork and Corded details, focusing on structure. These are  intermediate stitches for creating beautiful patterns on fabric.  Participants will learn how carefully placed holes, stitched edges and negative space can introduce lightness and texture into fabric. Along the way, Agy will share practical tips and techniques for working cleanly and confidently, helping you tra	CULTURE	LITTLE INDIA CONSERVATION AREA, 29 PERAK ROAD, Singapore 208146	1.30463121379269	103.853449303785	2026-07-25 00:00:00	2026-07-25 00:00:00	https://www.sgculturepass.gov.sg/events/321413?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.647	2026-04-06 08:54:46.954	6	4	Rochor
199	Ma mère l’Oye: SNYO with Singapore Ballet	The Singapore Ballet stars in Ravel's enchanting Mother Goose (Ma mère l'Oye), bringing scenes from tales such as Sleeping Beauty, Beauty and the Beast, Little Tom Thumb and more to life, accompanied by the Singapore National Youth Orchestra.   The SNYO, under the baton of their Music Director Joshua Tan, also perform Schubert's lively Symphony No.2 as well as Brahms's Academic Festival Overture, so named as a tribute to the University of Breslau for honouring him with a doctorate in music in 1881.  Featuring Singapore National Youth Orchestra / Joshua Tan,  SNYO Music Director / Singapore Ballet  Programme Brahms - Academic Festival Overture,  Op. 80Schubert - Schubert Symphony (No. 2, with choreography by Choo-San Goh) Ravel - Ma Mère l'Oye (Mother Goose)  Accessibility options: Wheelchair accessible\nGenres: dance, family-friendly, senior-friendly, accessibility-friendly, couple-friendly\nCategory: TBA\nLanguage: English\nAccessibility: Wheelchair accessible\nPrice: From $20	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-06-12 00:00:00	2026-06-13 00:00:00	https://www.sgculturepass.gov.sg/events/YOT2624-1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.556	2026-04-06 08:54:46.879	6	4	Singapore River
610	Attorneys, deputies and decision-making	Join us for the second webinar in OPG's series, where we'll be focusing on attorneys, deputies and decision-making under the MCA 2005.	CULTURE	Online	1.3521	103.8198	2026-04-15 11:30:00	2026-04-15 12:30:00	https://www.eventbrite.co.uk/e/attorneys-deputies-and-decision-making-tickets-1978156011882	CANCELLED	GOVERNMENT_API	2026-04-04 07:13:18.673	2026-04-06 07:36:42.538	6	5	Bishan
851	Almost full	Unlock the secrets of your future! Join Ling for a free Face Reading seminar in Singapore to master the 4 dimensions of Love, Wealth & more.	CULTURE	151 Lorong Chuan, Singapura, 556741, Singapura	1.35206196118771	103.860698338514	2026-04-07 10:30:00	2026-04-07 13:00:00	https://www.eventbrite.com/e/face-reading-workshop-free-to-attend-tickets-1986155016119?aff=ebdssbcitybrowse	CANCELLED	GOVERNMENT_API	2026-04-05 04:22:33.015	2026-04-05 12:29:37.623	6	5	Serangoon
238	Singapore Brompton Bike Tour	Cycle on a Brompton folding bicycle along the rustic Rail Corridor to the historic Civic District. Check out the interesting flora and fauna along the way, and experience some local food too. Meet your STB Licensed Tour Guide at 808 CYCLES located at KAP Mall, and then set off for the Old Bukit Timah Railway Station along the Rail Corridor. Stop by for a quick local breakfast near to SkyOasis @ Dawson (one of our newest public housing projects).  Continue on to the Singapore River via Alexandra Canal PCN, stopping by historic sites such as the Elgin Bridge, Raffles Landing Site, Cavenagh Bridge, Victoria Theatre & Victoria Concert Hall, Anderson Bridge, National Gallery Singapore, Marina Bay etc. Also to Kampong Glam & Little India if time permits!\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $100	CULTURE	EAGLEWINGS CINEMATICS @ KAP, 9 KING ALBERT PARK, Singapore 598332	1.3369739915192	103.779316558394	2025-10-26 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/501109?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.612	2026-04-06 08:54:46.928	6	4	Bukit Timah
270	Monopoly: HIDDEN Singapore – Chinatown	Inspired by the classic board game and brought to life with HIDDEN’s signature storytelling, MONOPOLY: HIDDEN Singapore turns the city into an in-world adventure. Hit the streets with Mr. Monopoly and his cheeky companion, Void Deck Cat, as Singapore’s neighbourhoods become living MONOPOLY boards. Every corner hides a story. Discover hidden gems, uncover forgotten histories, and unlock surprise rewards in this first-of-its-kind experience.   In the Chinatown Edition, your adventure kicks off by passing GO! at KELE where you will receive a Utility Bag packed with MONOPOLY Money that you can spend, and a limited-edition Chance Card souvenir that unlocks exclusive perks when revealed.   Between century-old clan houses, shophouse corridors, and buzzing wet-market corners, you’ll find Property Space cards tucked into unexpected pockets of the neighbourhood, turning real streets into your own game board.  Advance by solving simple challenges to unlock digital Community Chest cards revealing 	CULTURE	KRETA AYER CONSERVATION AREA, 2 SMITH STREET, Singapore 058917	1.28202349097139	103.84487597175	2026-02-19 00:00:00	2026-08-17 00:00:00	https://www.sgculturepass.gov.sg/events/191168?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.659	2026-04-06 08:54:46.962	6	4	Outram
274	Mazu Heritage Tour: Goddess of the Sea An ICH Journey Through Singapores Maritime Past	Discover the fascinating world of Mazu (妈祖), the Goddess of the Sea, worshipped for protecting sailors and guiding fishermen safely home. Today, she remains a symbol of protection, resilience and the enduring bond between people and the sea. Begin your journey at the Thian Hock Keng Temple, where early seafarers prayed for safe voyages. This temple is a masterpiece of traditional Hokkien architecture. The final stop is the breathtaking Fu Ning, the world's largest traditional chinese wooden sailing boat docked at Raffles Marina. Step on board this majestic vessel, a floating altar, here, Mazu’s spirit watches over all who continue to seek the sea. This isn’t just a heritage tour — it’s a journey through myths and belief, inviting you to experience Singapore as its early seafarers did and rediscover the sea’s sacred beauty.  The tour requires a minimum of 10 participants to proceed.  探索妈祖（妈祖）的神奇世界。妈祖被尊奉为海上守护神，守护航海者，并引领渔民平安归来。时至今日，她依然象征着守护、坚韧，以及人与大海之间深厚而持久的联系。  旅程从天福宫（Thian Hock Keng Tem	CULTURE	SINGAPORE 'YU HUANG GONG' TEMPLE OF HEAVENLY JADE EMPEROR, 158 TELOK AYER STREET, Singapore 068613	1.28132068979996	103.847451460985	2026-03-06 00:00:00	2026-08-29 00:00:00	https://www.sgculturepass.gov.sg/events/lite_mazutour2026?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.665	2026-04-06 08:54:46.965	6	4	Downtown Core
235	Balik Kampong: A Journey from Past to Present	In a nation full of skyscrapers lies the last remaining village on mainland Singapore, also known as Kampong Lorong Buangkok. Let’s go on an eye-opening Kampong Tour to relive the good old days and experience a slice of Singapore’s almost-forgotten history.  Together with our tour guide, we’ll discover the stories of the kampong and the tight-knit community who still resides here. Learn about the transformation of housing in Singapore, from villages to HDB, and find out about the transition process and the sacrifices that were made by its people.  As we explore the premises of this charming village where time seemed to have stood still, you’ll get a first-hand experience of life that existed before Singapore’s rapid urbanisation. Step into an actual kampong house, say hello to the residents and learn to play some old-school games (five stones, zero-point and more). You will also get to have a friendly chat with the owner (Mdm Sng) of Kampong Lorong Buangkok and hear some captivating st	CULTURE	KAMPONG LORONG BUANG KOK, 7 LORONG BUANG KOK, Singapore 547557	1.38341297834904	103.878150535943	2025-12-03 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/297494?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.608	2026-04-06 08:54:46.925	6	4	Sengkang
271	Experiencing Nyonya Kebaya Fashion	Immerse yourself in the rich tradition of Peranakan culture with this hands-on workshop dedicated to the iconic Nyonya Kebaya. Participants will explore the fascinating history and significance of the Kebaya, discover ways to wear it, and enjoy the unique experience of pairing it with the sarong. Topics include the essence of Nyonya Kebaya and Peranakan culture, personalising the Nyonya Kebaya through Body Proportion Analysis, Fit-and-Flatter Strategies, Colour Profiling and Sulam Design.     This workshop will be facilitated by Mr. Raymond Wong who has embroidered almost every Kebaya worn by the female cast members of the popular Emerald Hill drama series. He was awarded the Stewards of Intangible Cultural Heritage Award 2023 by the National Heritage Board.     Join us for an unforgettable cultural experience to learn the art of wearing the Nyonya Kebaya and gain a deeper appreciation for the heritage it represents\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $100	CULTURE	111 EAST COAST ROAD, Singapore 428801	1.30584898967439	103.904453626826	2025-09-01 00:00:00	2026-08-22 00:00:00	https://www.sgculturepass.gov.sg/events/lite_experiencingnyonyakebayafashion1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.66	2026-04-06 08:54:46.963	6	4	Marine Parade
18	SSO Gala: Shostakovich with Leonidas Kavakos & Hannu Lintu	This powerhouse combination of famed Greek violin virtuoso Leonidas Kavakos and SSO Music Director-designate Hannu Lintu is one you won’t want to miss. Witness the full fury and ultimate triumph of Shostakovich in his relentless First Violin Concerto as well as his Seventh Symphony. Recorded in the history books for its role during the devastating 872-day Siege of Leningrad, the Leningrad Symphony is famed for being played there in 1942 under desperate circumstances and deliberately broadcast over public radio in bitter defiance at the enemy.  FEATURING Singapore Symphony Orchestra  Hannu Lintu, conductor  Leonidas Kavakos, violin*  PROGRAMME SHOSTAKOVICH Violin Concerto No. 1 in A minor, Op. 77*  SHOSTAKOVICH Symphony No. 7 in C major, Op. 60 “Leningrad”  Accessibility Options: Wheelchair accessible\nGenres: music\nCategory: General\nLanguage: English\nPrice: From $38	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-04-09 00:00:00	2026-04-10 00:00:00	https://www.sgculturepass.gov.sg/events/SOT2615-1a?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.284	2026-04-06 08:54:46.631	6	4	Singapore River
41	Sayaka Shoji & Masaaki Suzuki / Mozart and Kalliwoda	Conductor Masaaki Suzuki and violinist Sayaka Shoji are two of the most eminent Japanese personalities in the classical music world. Both make welcome returns at the Singapore Symphony to present Mozart’s delightful Violin Concerto No. 5 and two Romantic symphonies by Bohemian composer Jan Kalliwoda (1801–1866), often called the missing symphonic link between Beethoven and Schumann.   FEATURING  Singapore Symphony Orchestra  Masaaki Suzuki, conductor  Sayaka Shoji, violin*  PROGRAMME KALLIWODA Symphony No. 5 (Asian Premiere) MOZART Violin Concerto No. 5 in A major, K. 219 “Turkish”*  KALLIWODA Symphony No. 7 (Asian Premiere)  Accessibility Options: Wheelchair accessible\nGenres: music\nCategory: General\nLanguage: English\nPrice: From $15	CULTURE	VICTORIA CONCERT HALL, 11 EMPRESS PLACE, Singapore 179558	1.28833992689454	103.851652282501	2026-04-17 00:00:00	2026-04-18 00:00:00	https://www.sgculturepass.gov.sg/events/SOT2616-1a?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.317	2026-04-06 08:54:46.669	6	4	Singapore River
253	The Resound Collective Dennis Lee Piano Series	As part of Resound Collective’s 10th Anniversary, we are proud to announce the Dennis Lee Piano Series (DLPS), a new piano series that showcases our rich pool of local pianists, in concert with the country’s top chamber orchestra. The series is named after the late Penang-born pianist Dennis Lee (1946-2023), a highly respected Malaysian/Singaporean pianist, teacher, and chamber music advocate.  The inaugural concert on 11th July 2026 at the Yong Siew Toh Conservatory of Music Concert Hall features two popular piano concertos – Beethoven’s Third and Fourth Piano Concertos – with brilliant young soloists Abigail Sin and Lin Xiangning performing with re:Sound, led by Yang Shuxiang. The bold programme includes a reprise of Stravinsky’s iconic Concerto for Strings, from re:Sound’s very first concert in August 2016.  PROGRAMME  Beethoven Piano Concerto no. 3 in C Minor (Soloist Abigail Sin)  Intermission – 20 min  Stravinsky Concerto for Strings in D   Beethoven Piano Concerto no. 4 in G Maj	CULTURE	YONG SIEW TOH CONSERVATORY OF MUSIC, 3 CONSERVATORY DRIVE, Singapore 117376	1.30217247368966	103.772946870156	2026-07-11 00:00:00	2026-07-11 00:00:00	https://www.sgculturepass.gov.sg/events/DLPS2026?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.635	2026-04-06 08:54:46.945	6	4	Clementi
269	Legally Blonde – The Musical	The international West End and Broadway smash hit musical comedy Legally Blonde – The Musical is strutting into Singapore this July with a bold, high-energy new production from Singapore Repertory Theatre.  Unapologetically stylish and powered by confidence, Elle Woods is ready to take law school by storm - proving that ambition and heart can take you anywhere. What begins as a quest for love quickly becomes something bigger: a joyful journey of self-belief, friendship and truly owning who you are. This is Legally Blonde with its wit turned up, in a fresh reimagining that’s sleek and glamorous. Expect show-stopping songs, big laughs, and a feel-good celebration with a whole lot of pink power. Celebrated for her performances as Éponine (Les Misérables) and Eliza (Hamilton), West End star Nathania Ong will take centre stage as a fearless new Elle Woods, bringing fresh attitude and unstoppable star power to this iconic role.\nGenres: theatre, music\nCategory: General\nLanguage: English\nPrice	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-07-28 00:00:00	2026-08-16 00:00:00	https://www.sgculturepass.gov.sg/events/legally0826?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.657	2026-04-06 08:54:46.961	6	4	Singapore River
32	Bookbinding Workshops by Based Book Arts / Case Binding	During this 5-hour workshop, participants will get to learn basic bookbinding skills and how to handcraft a hardcover book with French Link stitch.  Participants will be able to customise their books by choosing from blank and/or dotted grid pages and from a variety of colours for the cover and thread.  Bring home the finished product and use it as a notebook, sketchbook or gift it to a loved one.  All materials and tools provided.  No experience needed.  Maximum 6 people per class.  Book size 150mm x 198mm 128 pages  Paper 100gsm Acid-free Fountain pen friendly  Fee SG$219  Venue Based Book Arts Work + Store Building  71 Lor 23 Geylang, #03-15, Singapore 388386  Direction We are just a 3-minute walk from Aljunied MRT Station, Exit B. After exiting, cross the overhead bridge and you will find us on the opposite side - grey building. Please arrive 10 minutes before the workshop starts and wait at the lift lobby, as an access card is required to use the lift. We’ll come down to meet you!	CULTURE	WORK + STORE (71G), 71 LORONG 23 GEYLANG, Singapore 388386	1.31626755493137	103.880856083232	2025-09-14 00:00:00	2026-04-14 00:00:00	https://www.sgculturepass.gov.sg/events/570845?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.304	2026-04-06 08:54:46.657	6	4	Kallang
209	Creative Stone Seal Carving Workshop	In this hands-on session, participants will be introduced to the traditional art of Chinese seal carving, reimagined with modern tools and accessible design motifs. The workshop includes sketching out ideas, learning carving techniques, and printing the finished seal on paper. Each participant will create a unique, hand-carved artwork to take home.  This session focuses on creativity, craftsmanship, and the quiet joy of working with your hands. No prior art experience is needed—just a willingness to try something new in a relaxed, guided setting. All workshop materials will be provided, including carving tools and materials. It’s a calm, inspiring experience perfect for anyone curious about traditional art forms with a modern twist.  To make your experience even more enjoyable, we offer complimentary drinks, including packet drinks, instant tea, and coffee, at our cosy studio.\nGenres: visualArts, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $100	CULTURE	HOPE CHURCH SINGAPORE, 200 JALAN SULTAN, Singapore 199018	1.30397881313463	103.861554245252	2025-10-11 00:00:00	2026-06-25 00:00:00	https://www.sgculturepass.gov.sg/events/lite_creativestonesealcarving1?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.57	2026-04-06 08:54:46.89	6	4	Rochor
47	Esplanade Presents | Pesta Raya An Esplanade Commission La Luna by Teater Ekamatra	Inspired by the acclaimed 2023 film by director M. Raihan (Clover Films and Papahan Films), La Luna tells the story of a small village thrown into quiet turmoil by the arrival of a modern lingerie shop run by the enigmatic Hanie. Her presence disrupts long-standing social norms, awakening desires that were once buried.  As relationships deepen and tensions rise, the village is forced to confront its hypocrisies, torn between tradition and change, conformity and desire, belief and personal freedom.  Premiering in 2023, La Luna was Singapore’s entry for the 97th Academy Awards (2025) in the Best International Feature Film category. The film has screened at prestigious festivals such as the Tokyo International Film Festival, Jogja-Netpac Asian Film Festival, IFFR, and Shanghai International Film Festival. This stage adaptation features an all-star cast of theatre veterans, including Munah Bagharib, Fir Rahman, Farhana M Noor, Sani Hussin, Fauzie Laily, Siti Khalijah Zainal, Rizman Putra, 	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-04-16 00:00:00	2026-04-19 00:00:00	https://www.sgculturepass.gov.sg/events/laluna0426?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.326	2026-04-06 08:54:46.68	6	4	Singapore River
15	Journey to the West - Street Dance Performance	Experience Journey to the West, a powerful dance performance that explores the body as both archive and battleground. Through a corporeal archaeology, the work unearths what lineages leave behind in muscle, memory, and silence—revealing how cultural inheritance lives within the physical body. Guests are invited to arrive early to engage with an exhibition and tea reception, offering insight into the artistic context and themes that shape the performance.  Witness a striking fusion of Krump and movements inspired by Chinese ethnic and tribal traditions, as dancers excavate, dismantle, and reorder cultural symbols through movement. Sound and physicality are deeply intertwined, with breath, impact, and gesture contributing to the sonic environment. Journey to the West traces the fractures and resilience of diasporic identity, inviting audiences into a visceral encounter with ancestry, displacement, and transformation.  Accessibility Options: Wheelchair accessible\nGenres: dance, family-fri	CULTURE	SINGAPORE ART MUSEUM (TANJONG PAGAR DISTRIPARK), 39 KEPPEL ROAD, Singapore 089065	1.27187782800446	103.836752395821	2026-03-04 00:00:00	2026-04-06 00:00:00	https://www.sgculturepass.gov.sg/events/p604ekzta?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.28	2026-04-06 08:54:46.625	6	4	Outram
592	Master White Dragon 白龙王子 Cultural Extravaganza 华彩	“Master White Dragon” is Cultural Medallion and Singapore Chinese Culture Contribution Award recipient Goh Boon Teck’s newest theatrical offering that melds street cons with journalistic justice, incense-burning faith with awakening conscience.  The play takes place at the Sembawang Temple where DJ Ding Zai, a small-time street hustler is mistaken for the “reincarnation of the White Dragon Prince” until he meets Zhen Zhen, a journalist obsessed with exposing the truth. The two adversaries engage in a battle of wits filled with chaos and comedy, but as crises mount and unexpected “miracles” occur, these sworn enemies are forced into an unlikely alliance. Together, they end up protecting a group of earnest, lovable believers.  This performance is commissioned by SCCC as part of Cultural Extravaganza 2026.   Please visit singaporen.sg/ce for more information.  Accessibility options: Wheelchair accessible\nGenres: theatre, family-friendly, senior-friendly, accessibility-friendly, couple-fri	CULTURE	SINGAPORE CHINESE CULTURAL CENTRE, 1 STRAITS BOULEVARD, Singapore 018906	1.27582919242099	103.849576388626	2026-05-09 00:00:00	2026-05-17 00:00:00	https://www.sgculturepass.gov.sg/events/ce2026a?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-04 07:10:32.818	2026-04-06 08:54:46.788	6	4	Downtown Core
142	Esplanade Presents Limelight 2026 Temasek Wind Ensemble	Embark on a musical adventure that moves between legend, nostalgia, fantasy, and fun. This dynamic programme by the Temasek Wind Ensemble showcases the incredible range of the wind band, from bold cinematic soundscapes inspired by myth and epic storytelling, to music drawn from beloved films, anime, musicals, and pop culture. Audiences will journey through vibrant musical worlds, with soaring heroic themes, moments of lyrical beauty, electrifying rhythms, and even a touch of playful humour. Along the way, smaller ensembles highlight the artistry within the band. A delicate woodwind feature brings a moment of lyrical charm, while a spirited percussion showcase reimagines a familiar classical melody in an unexpected way.   The programme also spotlights the expressive voice of the saxophone in a heartfelt solo feature. Filled with colour, imagination, and energy, this concert celebrates music’s power to transport us, whether to distant worlds, cherished memories, or simply an evening of j	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-05-19 00:00:00	2026-05-19 00:00:00	https://www.sgculturepass.gov.sg/events/donatss0526?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.472	2026-04-06 08:54:46.794	6	4	Singapore River
145	Esplanade Presents Limelight 2026 Bendemeer Secondary School Concert Band	Under the direction of alumnus Mr Joseph Teo, the Bendemeer Secondary School Concert Band returns once again to Esplanade’s Limelight concert series. From cinematic masterpieces to chart-topping hits, join the band for an unforgettable experience that bridges generations and genres! Highlights include Joe Hisaishi’s Departure, Masanori Taruya’s The Last Letter from Murdoch, as well as pop favourites such as YOASOBI Medley, set within a wider programme that showcases the band’s ever evolving musical identity.  Bringing the arts to communities in need through Limelight.  Half of the ticket proceeds will go toward supporting Esplanade’s community engagement programmes which bring the arts to at-risk youth, the elderly, people with special needs and other underserved communities.  Accessibility options: Relaxed performance\nGenres: music, family-friendly, accessibility-friendly\nCategory: TBA\nLanguage: English\nAccessibility: Relaxed performance\nPrice: From $15	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-05-22 00:00:00	2026-05-22 00:00:00	https://www.sgculturepass.gov.sg/events/donabss0526?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.476	2026-04-06 08:54:46.798	6	4	Singapore River
178	Peter & Blue's Treasure Hunt 2026	Created by Janek Schergen, Peter & Blue’s Treasure Hunt invites young audiences on a joyful ballet adventure. Join Peter, his dog Blue, and cat Calico as they explore Singapore’s iconic landmarks—like the zoo, beach, and botanical gardens—on a quest to find hidden treasures. Guided by Mr. Timothy and joined by the Blueberry Boys and Apple Blossom Girls, this playful production blends storytelling and dance to spark curiosity, imagination, and delight in children and families alike.    Perfect for preschool groups and children aged 2 and up, Singapore Ballet’s Peter & Blue series offers an engaging and interactive theatre experience complete with lively narration, fun audience moments, an exciting lucky draw, and a post-show meet-and-greet with the cast.     Secure your seats now and let the magic of Peter & Blue’s Treasure Hunt light up your little one’s day.  Accessibility Options: Wheelchair accessible\nGenres: dance, family-friendly, accessibility-friendly\nCategory: TBA\nLanguage: Eng	CULTURE	SCHOOL OF THE ARTS (SOTA), 1 ZUBIR SAID DRIVE, Singapore 227968	1.29936480411316	103.848687419363	2026-05-27 00:00:00	2026-05-31 00:00:00	https://www.sgculturepass.gov.sg/events/peterblue0526?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.525	2026-04-06 08:54:46.85	6	4	Museum
133	Chinese Mask Painting: Colours of Culture	Discover the cultural richness of Chinese mask painting in this 1.5 hours workshop. Masks are integral to traditional Chinese opera and were once commonly seen in Singapore’s temple festivals and community performances, conveying virtues, vices and character traits.  Participants will learn the history, symbolism and techniques of mask painting before creating their own colorful masks. The workshop connects past and present, encouraging hands-on exploration of an expressive art form cherished across generations.  Brought to you by Trendsen Cultural Enterprise. Use your $100 SG Culture Pass credits for this workshop.  Note: The workshop will be conducted either at Arts Resource Hub @ 42 Waterloo Street or a classroom at Waterloo Centre. Both locations are located within 3 mins walk from Bras Basah MRT Station Exit E and 5 mins walk from Bencoolen MRT Station Exit B. Participants will receive an email with the exact location at least three days before the workshop.  Accessibility Options	CULTURE	42 WATERLOO STREET, Singapore 187951	1.29839675246549	103.850923236615	2026-03-28 00:00:00	2026-05-16 00:00:00	https://www.sgculturepass.gov.sg/events/633415?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.458	2026-04-06 08:54:46.783	6	4	Museum
42	Theatre Lab 6.0 Tapestry	Theatre Lab embraces the concept of a theatre laboratory or incubator, where aspiring theatre makers come together to develop their ideas into tangible stage productions. The key components of the laboratory is to nurture, train, and inspire artists, leaders, and younger practitioners through an artist development program and enable these theatre makers to creatively engage with communities and audiences, redefining perceptions of theatre.   Throughout the journey, the laboratory provides mentorship with key leaders in the theatre community and participants are guided every step of the way, nurturing their raw ideas and transforming them into reality. The 6th edition of Theatre Lab focuses on the crucial role a theatre director plays in every stage of a production, from the initial planning and conceptualization to the final performance.  Accessibility Options: Wheelchair accessible\nGenres: theatre, family-friendly, senior-friendly, accessibility-friendly\nCategory: TBA\nLanguage: Englis	CULTURE	SINGAPORE ART MUSEUM (TANJONG PAGAR DISTRIPARK), 39 KEPPEL ROAD, Singapore 089065	1.27187782800446	103.836752395821	2026-04-17 00:00:00	2026-04-18 00:00:00	https://www.sgculturepass.gov.sg/events/lite_theatrelab6tapestry?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.319	2026-04-06 08:54:46.67	6	4	Outram
43	Cyrano de Bergerac: A Cantonese Opera Interpretation	Cantonese opera maestro Law Kar Ying brings his new production, Cyrano de Bergerac, to Singapore – a work refined over 10 years of artistic dedication. The production was originally presented at the Hong Kong Chinese Opera Festival 2024 and will be staged in Singapore for the first time in a refreshed, adapted version with local Cantonese opera troupe, OperaWorks (Singapore), at Singapore Chinese Cultural Centre (SCCC) on 18 and 19 April 2026.     This is a joint initiative by SCCC and National Arts Council, supported by the Ministry of Culture, Community and Youth and the Embassy of France in Singapore. Inspired by Cyrano de Bergerac, the production reimagines the French literary classic through the lens of Cantonese opera, and relocates its setting from France to the Ming Dynasty’s Tumu Crisis.     The performance celebrates the 61st anniversary of diplomatic relations between Singapore and France, and marks a significant milestone in cultural exchange among Singapore, France, and Ho	CULTURE	SINGAPORE CHINESE CULTURAL CENTRE, 1 STRAITS BOULEVARD, Singapore 018906	1.27582919242099	103.849576388626	2026-04-19 00:00:00	2026-04-19 00:00:00	https://www.sgculturepass.gov.sg/events/opera0426?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.32	2026-04-06 08:54:46.674	6	4	Downtown Core
36	JASS Spotlight Series: JUNK	Experience the future of jazz in Singapore with the JASS Spotlight Series, a monthly live showcase celebrating outstanding youth jazz talent at the iconic The Jazz Loft @ Blu Jaz. Each edition spotlights a rising star in an intimate setting, championing the next generation of jazz excellence. This April, catch JUNK, a Singapore-based jazz-funk ensemble led by classical-contemporary pianist Amery Reuben. Blending funk, Latin rhythms, New Orleans second-line grooves, progressive rock and jazz fusion, JUNK delivers high-energy, groove-driven performances that are both rhythmically tight and irresistibly danceable. The band performs original compositions alongside bold reimagining’s inspired by contemporary jazz powerhouses such as Snarky Puppy, Chick Corea and The Funky Knuckles. Having appeared at venues and festivals including Esplanade’s Jazz in July, JUNK has quickly built a reputation as one of Singapore’s most exciting jazz-funk outfits.   JUNK Amery Reuben  – Piano Avery Chan  – Gu	CULTURE	KAMPONG GLAM CONSERVATION AREA, 11 BALI LANE, Singapore 189848	1.30063100774606	103.85894459936	2026-04-17 00:00:00	2026-04-17 00:00:00	https://www.sgculturepass.gov.sg/events/lite_jassspotlight202604?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.31	2026-04-06 08:54:46.662	6	4	Rochor
49	Coastal Walk, Food And Stories By Singapore's Indigenous Community	Explore the last remaining space for the Orang Pulau community to dock their sampans and practice their indigenous maritime crafts.  Sharing of Anecdotes and Tour – Discover the history and identity of the Orang Laut/Pulau community, their advocacy for cultural preservation, and the importance of supporting marginalised groups. Learning from Former Islanders – Learn about the sustainable practices of the Orang Laut/Pulau, theicommunity space at West Coast Park and the traditional Bubu traps. Jong Building Activity – Understand the cultural significance of the Jong, a traditional boat, and assemble a model. Tour of Heritage Garden – Explore native plants, enjoy games or edible plant tastings, and savour food prepared by community members.  Accessibility Options: Wheelchair accessible\nGenres: heritage, family-friendly, senior-friendly\nCategory: General\nLanguage: English\nPrice: From $98	CULTURE	CITYSPROUTS @ WESTCOAST, 40 WEST COAST FERRY ROAD, Singapore 129630	1.29315356375623	103.763977915147	2025-09-12 00:00:00	2026-04-19 00:00:00	https://www.sgculturepass.gov.sg/events/557242?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.328	2026-04-06 08:54:46.682	6	4	Clementi
604	Wagner’s Siegfried	The Orchestra of the Music Makers continues with the Singaporean premiere of the third instalment of Wagner's Ring Cycle. Conductor Lü Shao-Chia and a cast of internationally acclaimed singers, several of whom return to reprise their roles, bring Wagner's epic vision to life.    Richard Wagner's Ring Cycle stands as one of Western opera's most ambitious undertakings—four works that reimagine Norse and Germanic mythology. Composed over three decades, the cycle demands extraordinary forces and stamina from both performers and audiences, but rewards them with some of the most transformative music ever written.    In Siegfried, a young hero reforges his father's broken sword and slays a dragon to claim a ring of power. He discovers a warrior woman trapped in an enchanted sleep, surrounded by flames. Only someone truly fearless can reach her—and Siegfried has never learned what fear means. When he wakes her with a kiss, she surrenders her immortality for love.   A semi-stage production sung	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-09-05 00:00:00	2026-09-05 00:00:00	https://www.sgculturepass.gov.sg/events/wagner0926?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-04 07:10:33.07	2026-04-06 08:54:46.968	6	4	Singapore River
197	Kampong Lorong Buangkok: Singapore’s Last Kampong	Step into Singapore’s last surviving kampung with this 1.5-hour guided journey at Kampong Lorong Buangkok. Explore its lanes, architecture, and heritage stories, and experience the charm of early Singapore, where neighbours knew one another by name and community ties were strong  Meet village head Miss Sng Mui Hong, who will share personal stories and open her home for a guided visit. Participate in traditional games like Chapteh and paper balls, gaining hands-on experience with cultural practices. By the end, you’ll leave with a deeper appreciation of Singapore’s kampung heritage and its role in shaping national identity\nGenres: heritage\nCategory: General\nLanguage: English\nPrice: From $48	CULTURE	KAMPONG LORONG BUANG KOK, 5 LORONG BUANG KOK, Singapore 547556	1.38341827216543	103.877972128472	2026-01-03 00:00:00	2026-06-07 00:00:00	https://www.sgculturepass.gov.sg/events/593229?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.552	2026-04-06 08:54:46.877	6	4	Sengkang
600	Palette Knife Painting Experience	About the Workshop The Palette Knife Painting Experience is a beginner-friendly workshop where participants will explore texture, colour, and layering with a palette knife in a simple, approachable way. With step-by-step guidance, you will learn how to apply, blend and build paint with the knife to create bold, textured effects.   Each participant will complete one textured palette knife painting on a 24 x 30 cm canvas. All materials are provided.  Theme options include: Abstract landscapes Florals Sunset skies Ocean-inspired textures  There are also hundreds of palette knife reference images available in the studio for inspiration. Participants are welcome to bring their own reference image, though not all images may be suitable. You can check with the instructor on the day to see if your image is achievable :)  Workshop Duration: 2.5 Hours\nGenres: visualArts, family-friendly, senior-friendly, couple-friendly\nCategory: General\nLanguage: English\nPrice: From $65	CULTURE	HOPE CHURCH SINGAPORE, 200 JALAN SULTAN, Singapore 199018	1.30397881313463	103.861554245252	2026-05-15 00:00:00	2026-06-28 00:00:00	https://www.sgculturepass.gov.sg/events/lite_paletteknifemay01?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-04 07:10:32.964	2026-04-06 08:54:46.901	6	4	Rochor
57	The Music of China's Magnificent Mountains: Darrell Ang and SCO	The Music of China's Magnificent MountainsA Musical Sensory Feast! Following the success of the previous concert season, eminent conductor Darrell Ang is working with SCO again to take the audience on a scenic tour of China through the magic of his baton. The audience can look forward to the Singapore premiere of Sketches of the Guizhou Ranges by Zhu Jian'er and Potraits of Mount Wuyi Landscape by Liu Bin. In addition, The Capriccio of the Mountain Folk Song by young Chinese composer Wang Dongxu, one of the winning works of the 2011 Singapore International Competition for Chinese Orchestral Composition, will be performed again by SCO Dizi musician Zeng Zhi, who premiered the piece.\nGenres: music, senior-friendly\nCategory: General\nLanguage: Mandarin, English\nPrice: From $20	CULTURE	FORMER SINGAPORE CONFERENCE HALL AND TRADE UNION HOUSE, 7 SHENTON WAY, Singapore 068810	1.27601990655194	103.848835345266	2026-04-25 00:00:00	2026-04-25 00:00:00	https://www.sgculturepass.gov.sg/events/darrell0426?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.34	2026-04-06 08:54:46.695	6	4	Downtown Core
99	Jejak Silam: Discover Archaeology	Name of event: Jejak Silam: Discover Archaeology Date: Saturday, 2 May 2026 Time: 11:00am - 12:30pm (approximately 90 mins) Venue: Gelam Room, Malay Heritage Centre Price: $28 per parent-child pair (Culture Pass eligible), suitable for children aged 5 and up   Step into the shoes of an archaeologist and uncover Singapore’s hidden stories together! In this hands-on activity, families will get to try out real excavation tools and techniques, and handle artefacts discovered within the Malay Heritage Centre compound.    Along the way, you’ll learn how archaeology helps piece together the layered histories of Kampong Gelam and the wider Malay world — one discovery at a time. Perfect for curious minds of all ages, this is a chance to experience the excitement of unearthing the past for yourself.    The programme is facilitated by artist Fazleen Karlan and ArCH Square - Singapore's first archaeology and intangible cultural heritage centre.\nGenres: heritage, family-friendly\nCategory: Advisory\n	CULTURE	ISTANA KAMPONG GLAM, 85 SULTAN GATE, Singapore 198501	1.30238549657531	103.859901864649	2026-05-02 00:00:00	2026-05-02 00:00:00	https://www.sgculturepass.gov.sg/events/9401505284317?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.4	2026-04-06 08:54:46.743	6	4	Rochor
132	Salesman之死 by Jeremy Tiang and Danny Yeo (SG)	In the spring of 1983, in a groundbreaking act of cross-cultural collaboration, Arthur Miller accepted an invitation to direct his play Death of a Salesman with an all-Chinese cast in Beijing, despite not speaking a word of Mandarin.  This extraordinary encounter, which Miller detailed in his memoir Salesman in Beijing, is the inspiration for Salesman之死, which centers on a young university professor who is summoned to the theatre for a special task: to interpret for Arthur Miller, who will soon arrive to direct his iconic play – in Mandarin. Meanwhile, the Chinese ensemble has never met a salesman. Will they be able to find common ground?  Warm and funny, it is a multilingual tale of cultural confusion, impossible translation, and unexpected encounters amid the chaos of theatre making.  Special Stage Seat Experience  What is the role of an audience member who's on stage and in-the-know? A limited number of stage seats are available for each show, offering audience members an exclusive 	CULTURE	VICTORIA THEATRE, 9 EMPRESS PLACE, Singapore 179556	1.28837880986783	103.85164931096	2026-05-15 00:00:00	2026-05-16 00:00:00	https://www.sgculturepass.gov.sg/events/SIFA2602?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.456	2026-04-06 08:54:46.782	6	4	Singapore River
138	An Esplanade Production PLAYtime! 2026 Together Created by Isabella Chiam	Gor Gor and Mei Mei are stuck at home, bored, restless and constantly bickering. With Mummy buried in a barrage of online meetings and no iPad within reach, there is no escape from the flat. What can the siblings possibly do with all this time? Will they try to get along for once? Join Gor Gor and Mei Mei as their little HDB flat transforms into a magical gateway to whimsical worlds, where they encounter quirky characters and embark on surprising little adventures. Together is an interactive theatre experience that celebrates the magic of imagination and play, in the lives of the little ones. Through the siblings' journey, see how children learn to manage challenges, solve problems and more importantly, practice listening and caring—all while learning how to play together. Together was first presented by Esplanade – Theatres on the Bay in Aug 2022 as part of PLAYtime!.  PIP says This is a performance that celebrates the power of imaginative play and the bonds that form when we play tog	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-05-02 00:00:00	2026-05-17 00:00:00	https://www.sgculturepass.gov.sg/events/together0526?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.466	2026-04-06 08:54:46.79	6	4	Singapore River
143	Esplanade Presents Limelight 2026 Victoria Junior College Symphonic Band	Having played at numerous public concerts over the years and garnering top awards in the Singapore Youth Festival, Victoria Junior College Symphonic Band returns to Limelight with a spectacular and iconic setlist! Journey through the galaxy with Star Wars, experience the soaring emotions of Les Misérables, and travel back in time with timeless classics of Queen.  Bringing the arts to communities in need through Limelight.  Half of the ticket proceeds will go toward supporting Esplanade’s community engagement programmes which bring the arts to at-risk youth, the elderly, people with special needs and other underserved communities.  Accessibility options: Relaxed performance\nGenres: music, family-friendly, accessibility-friendly\nCategory: TBA\nLanguage: English\nAccessibility: Relaxed performance\nPrice: From $15	CULTURE	DBS FOUNDATION OUTDOOR THEATRE, 1 ESPLANADE DRIVE, Singapore 038981	1.28880305036348	103.856003516592	2026-05-20 00:00:00	2026-05-20 00:00:00	https://www.sgculturepass.gov.sg/events/donavjc0526?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.473	2026-04-06 08:54:46.795	6	4	Singapore River
154	Chinese Ceramics: Crafting Culture by Hand	Explore the rich heritage of Chinese ceramics in this 1.5 hours hands-on workshop. Participants will learn the cultural significance and traditional techniques behind ceramic art, adapted for safe use with air-dry clay.  Guided activities allow participants to shape, decorate and paint their own artwork. The workshop combines creativity with cultural appreciation, making this ancient craft accessible for all ages.  Brought to you by Trendsen Cultural Enterprise. Use your $100 SG Culture Pass credits for this workshop.  Note: The workshop will be conducted either at Arts Resource Hub @ 42 Waterloo Street or a classroom at Waterloo Centre. Both locations are located within 3 mins walk from Bras Basah MRT Station Exit E and 5 mins walk from Bencoolen MRT Station Exit B. Participants will receive an email with the exact location at least three days before the workshop.  Accessibility Options: Wheelchair accessible\nGenres: visualArts, family-friendly, senior-friendly, accessibility-friendly	CULTURE	42 WATERLOO STREET, Singapore 187951	1.29839675246549	103.850923236615	2026-02-01 00:00:00	2026-05-23 00:00:00	https://www.sgculturepass.gov.sg/events/633427?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.49	2026-04-06 08:54:46.818	6	4	Museum
140	Ceramic and Pottery Workshop	90-minute pottery workshop combining traditional wheel throwing and ceramic painting techniques.  This comprehensive ceramics experience teaches participants fundamental pottery skills through hands-on wheel throwing followed by underglaze painting on pre-made pieces. Led by qualified instructors from Taoz Ceramics Studio, including founder Mr. Xiao Peng with over 10 years of ceramic arts experience and graduates from prestigious institutions like Nanjing University of the Arts and Nanyang Academy of Fine Arts, participants learn traditional clay shaping, centering techniques, and decorative painting methods that blend Chinese aesthetics with contemporary approaches.  This workshop excellently supports SG Culture Pass objectives by preserving and teaching traditional ceramic arts through experienced local and regional practitioners, fostering appreciation for handmade craftsmanship while providing accessible cultural education that connects participants with centuries-old pottery tradi	CULTURE	JEN SINGAPORE ORCHARDGATEWAY BY SHANGRI-LA, 277 ORCHARD ROAD, Singapore 238858	1.30048912114759	103.839325098352	2026-01-05 00:00:00	2026-05-17 00:00:00	https://www.sgculturepass.gov.sg/events/636363?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.469	2026-04-06 08:54:46.792	6	4	Orchard
232	Everyone Can Take Wow Pictures IV	Everyone Can Take Wow Pictures is a beginner-friendly mobile photography workshop that focuses on seeing rather than equipment.  Using only a smartphone, participants will learn the fundamentals of lighting, framing, and simple editing techniques to create WOW pictures.  The session is taught by Tan Chin Hock, award-winning photographer and inspiring founder of the social enterprise Holdinghands Studio. Chin Hock has taught over 1,000 learners, with an average 4.9-star Google rating, and is known for his engaging, practical, and confidence-building teaching style.  Through guided examples and hands-on practice, participants will learn how intentional observation and simple creative choices can create compelling images.  No prior photography experience is required, and no technical knowledge is assumed. The emphasis is on practical skills that participants can immediately apply in their daily lives using the phone they already own.    Learning Outcomes  By the end of the workshop, parti	CULTURE	FEI YUE FAMILY SERVICE CENTRE (BUKIT BATOK), 185 BUKIT BATOK WEST AVENUE 6, Singapore 650185	1.34703672763612	103.744977459595	2025-12-27 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/lite_everyonecantakewowpictures02?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.604	2026-04-06 08:54:46.922	6	4	Bukit Batok
250	Singapore Symphony Orchestra – 25/26 Friends Season Pass	Purchase an SSO Friends Season Pass and enjoy up to 25% savings on exciting SSO Subscription Concerts for our 2025/26 concert season (July 2025 to June 2026).  Enjoy the convenience of online redemption, wherever you are, whenever you like.    Additional special privileges:  10% savings on all other concerts presented by the Singapore Symphony, such as SSO Gala, SSO Pops and SSO Chamber Series.  Save on booking fees. Pay only a single $5 booking fee for every season pass that covers multiple tickets.  Be invited to exclusive Open Rehearsals not open to the public.    The following season passes are available:  3-Concert Friends Season Pass  -> 1 ticket redemption for 3 subscription concerts     6-Concert Gold Friends Season Pass  -> 1 ticket redemption for 6 subscription concerts    12-Concert Gold Friends Season Pass  -> 1 ticket redemption for 12 subscription concerts\nGenres: music\nCategory: General\nLanguage: English\nPrice: From $102	CULTURE	Singapore	1.3521	103.8198	2025-09-01 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/ssost2526?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.63	2026-04-06 08:54:46.939	6	4	Bishan
251	Nostalgic Foodie On Short Handle Totebag	Nostalgic Foodie On Short Handle Totebag Personalise your totebag by cyanotype printing and personal artistic expression. Participants will create cyanotype totebag prints inspired by our local favourite traditional snacks commonly enjoyed by everyone. Using reference images such as, Ice Gem Biscuits, Sweet Peanut Candy, Flying Fish, Haw flakes (San Za Beng), Kuih Telinga, Telinga, Potato Wheel Crackers, Mini Pineapple Jam, Lemon Puff Biscuits and many more. The session will begin with a brief introduction to the history of cyanotype printing, followed by a guided, hands-on activity on how to create your own print. Participants will then trace and translate their personal connections to food into meaningful artworks—celebrating both individuality and cultural identity through creative expression. Each totebag will become a unique, functional keepsake that reflects the richness of our food heritage, while serving as a personal canvas for artistic exploration. Duration: Approximately 2 h	CULTURE	RUBY INDUSTRIAL COMPLEX, 35 TANNERY ROAD, Singapore 347740	1.32610999426544	103.874966951589	2025-11-01 00:00:00	2026-07-01 00:00:00	https://www.sgculturepass.gov.sg/events/lite_250630007011nftotebag?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.632	2026-04-06 08:54:46.942	6	4	Kallang
264	华语儿童魔幻剧《大圣归来》(The Monkey King: Legendary Return)	The Legend of the Monkey King Returns begins with Sun Wukong trapped under the Five Finger Mountain, having lost his powers. The story follows his journey from a stubborn and rebellious monkey to becoming the legendary Great Sage. Through challenges and setbacks, Wukong learns courage, strength, and what it truly means to grow.  We hope for the Monkey King’s return not only because he is a hero, but because every child can see a bit of themselves in his story — the wish to become braver and stronger.  This production features elements of Chinese opera, martial arts, Chinese dance, and classic poetry, bringing rich Chinese cultural arts to young audiences in an engaging and accessible way.  Accessibility Options: Wheelchair accessible\nGenres: theatre, family-friendly, accessibility-friendly\nCategory: TBA\nLanguage: Mandarin\nAccessibility: Wheelchair accessible\nPrice: From $28	CULTURE	SINGAPORE CHINESE CULTURAL CENTRE, 1 STRAITS BOULEVARD, Singapore 018906	1.27582919242099	103.849576388626	2026-03-27 00:00:00	2026-07-26 00:00:00	https://www.sgculturepass.gov.sg/events/return0726?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.65	2026-04-06 08:54:46.956	6	4	Downtown Core
226	Pottery On-The-Wheel Experience	Unleash your inner artist with a hands-on Pottery On-The-Wheel Experience in the heart of Singapore. This 90-minute session is perfect for those who want to try their hand at the potter's wheel without committing to a long-term course. You will learn the foundational techniques of centering, coning, and pulling your very own ceramic piece under expert guidance. It is a wonderful way to de-stress while creating something functional and beautiful.  Beyond the wheel, you will gain a deeper appreciation for the history and heritage of both functional and contemporary ceramics. The studio provides a warm and inviting atmosphere where facilitators help you master the clay's rhythm. Whether you are looking for a unique weekend activity or a new creative outlet, this experience offers the perfect brief introduction to the world of pottery. Impress your friends and family with your handmade tableware once it is fired and glazed!\nGenres: visualArts\nCategory: General\nLanguage: English\nPrice: From	CULTURE	195 PEARL'S HILL TERRACE, Singapore 168976	1.28401889471841	103.841554531024	2026-03-11 00:00:00	2026-06-30 00:00:00	https://www.sgculturepass.gov.sg/events/p0zt1oeom?lang=en	PUBLISHED	GOVERNMENT_API	2026-04-01 01:18:56.595	2026-04-06 08:54:46.915	6	4	Outram
\.


--
-- Data for Name: activity_images; Type: TABLE DATA; Schema: public; Owner: gojio
--

COPY public.activity_images (image_id, activity_id, image_url, file_name) FROM stdin;
1	654	/uploads/1775415196763-135486267.jpg	ericchou.jpg
\.


--
-- Data for Name: activity_import_records; Type: TABLE DATA; Schema: public; Owner: gojio
--

COPY public.activity_import_records (import_record_id, activity_id, data_source_id, external_item_id, last_imported_at, is_current) FROM stdin;
52	58	4	sgculturepass:9401405931741	2026-04-06 08:54:46.696	t
53	59	4	sgculturepass:concert0426	2026-04-06 08:54:46.698	t
54	60	4	sgculturepass:650693	2026-04-06 08:54:46.699	t
55	61	4	sgculturepass:title0426	2026-04-06 08:54:46.7	t
56	62	4	sgculturepass:lite_mobilephotographyapril26	2026-04-06 08:54:46.702	t
58	64	4	sgculturepass:627944	2026-04-06 08:54:46.705	t
60	66	4	sgculturepass:564417	2026-04-06 08:54:46.708	t
4	10	4	sgculturepass:SOT2614-1a	2026-04-04 14:40:01.319	f
63	69	4	sgculturepass:9401483428061	2026-04-06 08:54:46.711	t
64	70	4	sgculturepass:YSF2617-1	2026-04-06 08:54:46.713	t
65	71	4	sgculturepass:tintinnabuli0426	2026-04-06 08:54:46.714	t
66	72	4	sgculturepass:wizard0426	2026-04-06 08:54:46.715	t
69	75	4	sgculturepass:614755	2026-04-06 08:54:46.718	t
82	88	4	sgculturepass:lite_believermusicguitarcajon0101afeb2026	2026-04-06 08:54:46.73	t
74	80	4	sgculturepass:lite_kuehmagnetworkshop2025	2026-04-06 08:54:46.72	t
5	11	4	sgculturepass:LIMINAL1	2026-04-05 15:00:36.715	f
72	78	4	sgculturepass:lite_sauceappreciationworkshop02	2026-04-06 08:54:46.907	t
75	81	4	sgculturepass:lite_caricature00008	2026-04-06 08:54:46.722	t
76	82	4	sgculturepass:lite_travelsketchingworkshop01	2026-04-06 08:54:46.723	t
77	83	4	sgculturepass:lite_heritageinacup2025	2026-04-06 08:54:46.724	t
79	85	4	sgculturepass:lite_heritagepainting01	2026-04-06 08:54:46.727	t
67	73	4	sgculturepass:STM26CPT	2026-04-06 08:54:46.717	t
83	89	4	sgculturepass:lite_believermusicvoiceandkeys0605jan2026	2026-04-06 08:54:46.732	t
8	14	4	sgculturepass:cmat0426	2026-04-06 08:54:46.622	t
20	26	4	sgculturepass:p8ps3yzuy	2026-04-06 08:54:46.646	t
84	90	4	sgculturepass:lite_believermusicvoiceandkeys0101afeb2026	2026-04-06 08:54:46.733	t
85	91	4	sgculturepass:lite_peranakantiles1	2026-04-06 08:54:46.734	t
86	92	4	sgculturepass:lite_kuehclay1	2026-04-06 08:54:46.735	t
87	93	4	sgculturepass:lite_hakkostainedglass1	2026-04-06 08:54:46.736	t
88	94	4	sgculturepass:555273	2026-04-06 08:54:46.737	t
89	95	4	sgculturepass:pkl6r5lgj	2026-04-06 08:54:46.738	t
62	68	4	sgculturepass:lite_spiceblendingworkshop01	2026-04-06 08:54:46.889	t
11	17	4	sgculturepass:lite_marathi2026akt	2026-04-06 08:54:46.629	t
71	77	4	sgculturepass:lite_artofnanyangsauce0	2026-04-06 08:54:46.905	t
73	79	4	sgculturepass:lite_saucediscoverytour01	2026-04-06 08:54:46.908	t
9	15	4	sgculturepass:p604ekzta	2026-04-06 08:54:46.625	t
38	44	4	sgculturepass:DPRE2026	2026-04-06 08:54:46.676	t
7	13	4	sgculturepass:p1leu65d5	2026-04-05 15:00:36.722	f
78	84	4	sgculturepass:lite_landscapepainting02	2026-04-06 08:54:46.725	t
6	12	4	sgculturepass:CONSTELL	2026-04-05 15:00:36.72	f
10	16	4	sgculturepass:VERONICA	2026-04-06 08:54:46.627	t
12	18	4	sgculturepass:SOT2615-1a	2026-04-06 08:54:46.631	t
50	56	4	sgculturepass:9401409110237	2026-04-06 08:54:46.694	t
13	19	4	sgculturepass:AVAN2026	2026-04-06 08:54:46.633	t
14	20	4	sgculturepass:traversing0426	2026-04-06 08:54:46.635	t
15	21	4	sgculturepass:pc0307ctj	2026-04-06 08:54:46.636	t
16	22	4	sgculturepass:AWE10YRS	2026-04-06 08:54:46.64	t
17	23	4	sgculturepass:pzrq939a4	2026-04-06 08:54:46.641	t
18	24	4	sgculturepass:pnvb0rvck	2026-04-06 08:54:46.643	t
19	25	4	sgculturepass:pwozk3f9y	2026-04-06 08:54:46.644	t
22	28	4	sgculturepass:donaamkss0426	2026-04-06 08:54:46.649	t
23	29	4	sgculturepass:lite_chinesecalligraphy00010	2026-04-06 08:54:46.65	t
45	51	4	sgculturepass:lite_joochiatpopiah25	2026-04-06 08:54:46.685	t
47	53	4	sgculturepass:BERAYA26	2026-04-06 08:54:46.688	t
24	30	4	sgculturepass:donasas0426	2026-04-06 08:54:46.652	t
25	31	4	sgculturepass:570844	2026-04-06 08:54:46.655	t
26	32	4	sgculturepass:570845	2026-04-06 08:54:46.656	t
27	33	4	sgculturepass:570840	2026-04-06 08:54:46.658	t
28	34	4	sgculturepass:570841	2026-04-06 08:54:46.659	t
29	35	4	sgculturepass:570843	2026-04-06 08:54:46.661	t
30	36	4	sgculturepass:lite_jassspotlight202604	2026-04-06 08:54:46.662	t
31	37	4	sgculturepass:lite_colourpencils01	2026-04-06 08:54:46.664	t
34	40	4	sgculturepass:lite_reink2026	2026-04-06 08:54:46.668	t
59	65	4	sgculturepass:621586	2026-04-06 08:54:46.706	t
3	9	4	sgculturepass:DBHAJEYX	2026-04-04 03:04:13.357	f
32	38	4	sgculturepass:lite_everyonecantakewowpictures1punggol	2026-04-06 08:54:46.665	t
48	54	4	sgculturepass:lite_nyttour4	2026-04-06 08:54:46.689	t
33	39	4	sgculturepass:lite_hotgirlshavestomachissues2026	2026-04-06 08:54:46.666	t
70	76	4	sgculturepass:lite_pandemicdjintroductory2025	2026-04-06 08:54:46.719	t
35	41	4	sgculturepass:SOT2616-1a	2026-04-06 08:54:46.669	t
36	42	4	sgculturepass:lite_theatrelab6tapestry	2026-04-06 08:54:46.67	t
37	43	4	sgculturepass:opera0426	2026-04-06 08:54:46.674	t
39	45	4	sgculturepass:nusantaraws0426	2026-04-06 08:54:46.677	t
68	74	4	sgculturepass:lite_djworkshop28jan	2026-04-06 08:54:46.854	t
40	46	4	sgculturepass:NOVA2026	2026-04-06 08:54:46.678	t
41	47	4	sgculturepass:laluna0426	2026-04-06 08:54:46.68	t
46	52	4	sgculturepass:SOT2617-1	2026-04-06 08:54:46.686	t
49	55	4	sgculturepass:prhudcbiu	2026-04-06 08:54:46.69	t
43	49	4	sgculturepass:557242	2026-04-06 08:54:46.682	t
44	50	4	sgculturepass:lite_chinesepainting00009	2026-04-06 08:54:46.684	t
2	8	4	sgculturepass:lite_novus2026	2026-04-01 03:21:00.886	f
51	57	4	sgculturepass:darrell0426	2026-04-06 08:54:46.695	t
81	87	4	sgculturepass:lite_believermusicguitarcajon0605feb2026	2026-04-06 08:54:46.729	t
157	163	4	sgculturepass:ycc0526	2026-04-06 08:54:46.829	t
144	150	4	sgculturepass:MIKKEL26	2026-04-06 08:54:46.81	t
147	153	4	sgculturepass:lite_batikpainting2026apr	2026-04-06 08:54:46.816	t
126	132	4	sgculturepass:SIFA2602	2026-04-06 08:54:46.782	t
148	154	4	sgculturepass:633427	2026-04-06 08:54:46.818	t
149	155	4	sgculturepass:293992	2026-04-06 08:54:46.819	t
151	157	4	sgculturepass:618624	2026-04-06 08:54:46.822	t
182	188	4	sgculturepass:time0626	2026-04-06 08:54:46.865	t
152	158	4	sgculturepass:278892	2026-04-06 08:54:46.823	t
153	159	4	sgculturepass:JOOCHIAT	2026-04-06 08:54:46.824	t
154	160	4	sgculturepass:AF26PPW3	2026-04-06 08:54:46.826	t
155	161	4	sgculturepass:SIFA2610	2026-04-06 08:54:46.827	t
156	162	4	sgculturepass:AFCC26P1	2026-04-06 08:54:46.828	t
158	164	4	sgculturepass:NAGOMI26	2026-04-06 08:54:46.831	t
139	145	4	sgculturepass:donabss0526	2026-04-06 08:54:46.798	t
159	165	4	sgculturepass:KALLANGT	2026-04-06 08:54:46.832	t
160	166	4	sgculturepass:GEYLANGT	2026-04-06 08:54:46.833	t
161	167	4	sgculturepass:542984	2026-04-06 08:54:46.834	t
163	169	4	sgculturepass:633392	2026-04-06 08:54:46.836	t
115	121	4	sgculturepass:320880	2026-04-06 08:54:46.77	t
165	171	4	sgculturepass:lite_batikpaintingart1	2026-04-06 08:54:46.839	t
103	109	4	sgculturepass:ASCENTBF	2026-04-06 08:54:46.756	t
167	173	4	sgculturepass:mahler0526	2026-04-06 08:54:46.842	t
171	177	4	sgculturepass:ladders0526	2026-04-06 08:54:46.848	t
168	174	4	sgculturepass:TOAPAYOH	2026-04-06 08:54:46.843	t
172	178	4	sgculturepass:peterblue0526	2026-04-06 08:54:46.85	t
123	129	4	sgculturepass:303261	2026-04-06 08:54:46.778	t
91	97	4	sgculturepass:9401498599645	2026-04-06 08:54:46.741	t
133	139	4	sgculturepass:lite_colouredpencils00012	2026-04-06 08:54:46.791	t
174	180	4	sgculturepass:pk3w1bup1	2026-04-06 08:54:46.856	t
176	182	4	sgculturepass:451542	2026-04-06 08:54:46.858	t
105	111	4	sgculturepass:278640	2026-04-06 08:54:46.758	t
177	183	4	sgculturepass:535650	2026-04-06 08:54:46.859	t
178	184	4	sgculturepass:505842	2026-04-06 08:54:46.86	t
179	185	4	sgculturepass:507364	2026-04-06 08:54:46.862	t
180	186	4	sgculturepass:650823	2026-04-06 08:54:46.863	t
181	187	4	sgculturepass:321424	2026-04-06 08:54:46.864	t
183	189	4	sgculturepass:563022	2026-04-06 08:54:46.866	t
175	181	4	sgculturepass:571915	2026-04-06 08:54:46.857	t
184	190	4	sgculturepass:pkvn6go89	2026-04-06 08:54:46.867	t
92	98	4	sgculturepass:paefv25gd	2026-04-06 08:54:46.742	t
150	156	4	sgculturepass:295896	2026-04-06 08:54:46.821	t
94	100	4	sgculturepass:SOT2618-1a	2026-04-06 08:54:46.744	t
118	124	4	sgculturepass:632924	2026-04-06 08:54:46.773	t
95	101	4	sgculturepass:9401545621725	2026-04-06 08:54:46.745	t
96	102	4	sgculturepass:9401544573149	2026-04-06 08:54:46.746	t
97	103	4	sgculturepass:9401508561117	2026-04-06 08:54:46.749	t
98	104	4	sgculturepass:613683	2026-04-06 08:54:46.75	t
99	105	4	sgculturepass:cmat0526	2026-04-06 08:54:46.751	t
100	106	4	sgculturepass:318002	2026-04-06 08:54:46.752	t
101	107	4	sgculturepass:317242	2026-04-06 08:54:46.753	t
102	108	4	sgculturepass:316470	2026-04-06 08:54:46.754	t
104	110	4	sgculturepass:SOT2619-1	2026-04-06 08:54:46.757	t
145	151	4	sgculturepass:SIFA2606	2026-04-06 08:54:46.812	t
108	114	4	sgculturepass:lwf0526	2026-04-06 08:54:46.761	t
107	113	4	sgculturepass:655496	2026-04-06 08:54:46.76	t
109	115	4	sgculturepass:father0526	2026-04-06 08:54:46.762	t
166	172	4	sgculturepass:lite_minitingkatpainting1	2026-04-06 08:54:46.84	t
110	116	4	sgculturepass:lite_whispersofthetwinquays1	2026-04-06 08:54:46.764	t
111	117	4	sgculturepass:633372	2026-04-06 08:54:46.766	t
112	118	4	sgculturepass:aflame0526	2026-04-06 08:54:46.767	t
113	119	4	sgculturepass:655267	2026-04-06 08:54:46.768	t
114	120	4	sgculturepass:riding0526	2026-04-06 08:54:46.769	t
116	122	4	sgculturepass:lite_pencildrawing0006	2026-04-06 08:54:46.771	t
170	176	4	sgculturepass:SIFA2608	2026-04-06 08:54:46.845	t
117	123	4	sgculturepass:SOT2620-1	2026-04-06 08:54:46.772	t
119	125	4	sgculturepass:634966	2026-04-06 08:54:46.774	t
142	148	4	sgculturepass:AF26PPW2	2026-04-06 08:54:46.804	t
121	127	4	sgculturepass:QUEENSTN	2026-04-06 08:54:46.776	t
162	168	4	sgculturepass:550155	2026-04-06 08:54:46.835	t
122	128	4	sgculturepass:fantasia0526	2026-04-06 08:54:46.777	t
124	130	4	sgculturepass:lite_journal260516	2026-04-06 08:54:46.779	t
164	170	4	sgculturepass:634938	2026-04-06 08:54:46.838	t
125	131	4	sgculturepass:SONICIFC	2026-04-06 08:54:46.781	t
128	134	4	sgculturepass:633402	2026-04-06 08:54:46.784	t
93	99	4	sgculturepass:9401505284317	2026-04-06 08:54:46.743	t
129	135	4	sgculturepass:AOLTRIAD	2026-04-06 08:54:46.785	t
130	136	4	sgculturepass:lite_swsymwu26	2026-04-06 08:54:46.786	t
132	138	4	sgculturepass:together0526	2026-04-06 08:54:46.79	t
120	126	4	sgculturepass:p9260550u	2026-04-06 08:54:46.775	t
134	140	4	sgculturepass:636363	2026-04-06 08:54:46.792	t
131	137	4	sgculturepass:p03p7h5pa	2026-04-06 08:54:46.787	t
138	144	4	sgculturepass:donatkgs0526	2026-04-06 08:54:46.797	t
169	175	4	sgculturepass:SIFA2607	2026-04-06 08:54:46.844	t
140	146	4	sgculturepass:SOT2621-1a	2026-04-06 08:54:46.799	t
143	149	4	sgculturepass:AF26PPW1	2026-04-06 08:54:46.807	t
141	147	4	sgculturepass:SGPRIVER	2026-04-06 08:54:46.8	t
137	143	4	sgculturepass:donavjc0526	2026-04-06 08:54:46.795	t
239	245	4	sgculturepass:555814	2026-04-06 08:54:46.934	t
240	246	4	sgculturepass:555810	2026-04-06 08:54:46.935	t
241	247	4	sgculturepass:550784	2026-04-06 08:54:46.936	t
277	283	4	sgculturepass:lite_cyanotypelantern02	2026-04-06 08:54:46.975	t
261	267	4	sgculturepass:pvpsujh4b	2026-04-06 08:54:46.959	t
245	251	4	sgculturepass:lite_250630007011nftotebag	2026-04-06 08:54:46.941	t
192	198	4	sgculturepass:593202	2026-04-06 08:54:46.878	t
202	208	4	sgculturepass:IMPROFUN	2026-04-06 08:54:46.942	t
246	252	4	sgculturepass:588426	2026-04-06 08:54:46.943	t
248	254	4	sgculturepass:BENG2026	2026-04-06 08:54:46.945	t
189	195	4	sgculturepass:600917	2026-04-06 08:54:46.873	t
249	255	4	sgculturepass:636727	2026-04-06 08:54:46.946	t
201	207	4	sgculturepass:188985	2026-04-01 03:21:01.168	f
198	204	4	sgculturepass:600916	2026-04-06 08:54:46.884	t
250	256	4	sgculturepass:kumar0726	2026-04-06 08:54:46.947	t
251	257	4	sgculturepass:634273	2026-04-06 08:54:46.948	t
252	258	4	sgculturepass:lite_koifishknife1	2026-04-06 08:54:46.949	t
256	262	4	sgculturepass:321413	2026-04-06 08:54:46.954	t
226	232	4	sgculturepass:lite_everyonecantakewowpictures02	2026-04-06 08:54:46.922	t
247	253	4	sgculturepass:DLPS2026	2026-04-06 08:54:46.944	t
258	264	4	sgculturepass:return0726	2026-04-06 08:54:46.956	t
234	240	4	sgculturepass:144171	2026-04-06 08:54:46.929	t
259	265	4	sgculturepass:lite_mtfujitexturedknife1	2026-04-06 08:54:46.957	t
260	266	4	sgculturepass:arte0826	2026-04-06 08:54:46.958	t
262	268	4	sgculturepass:lite_theartandsoulofbeadedshoes1	2026-04-06 08:54:46.96	t
253	259	4	sgculturepass:643470	2026-04-06 08:54:46.95	t
263	269	4	sgculturepass:legally0826	2026-04-06 08:54:46.961	t
264	270	4	sgculturepass:191168	2026-04-06 08:54:46.961	t
265	271	4	sgculturepass:lite_experiencingnyonyakebayafashion1	2026-04-06 08:54:46.962	t
266	272	4	sgculturepass:321414	2026-04-06 08:54:46.963	t
267	273	4	sgculturepass:chicken0826	2026-04-06 08:54:46.964	t
268	274	4	sgculturepass:lite_mazutour2026	2026-04-06 08:54:46.965	t
272	278	4	sgculturepass:626569	2026-04-06 08:54:46.97	t
188	194	4	sgculturepass:600927	2026-04-06 08:54:46.872	t
225	231	4	sgculturepass:lite_make3pastry	2026-04-06 08:54:46.921	t
255	261	4	sgculturepass:lite_seascape1	2026-04-06 08:54:46.953	t
273	279	4	sgculturepass:pzh00oysf	2026-04-06 08:54:46.971	t
274	280	4	sgculturepass:668048	2026-04-06 08:54:46.972	t
275	281	4	sgculturepass:651631	2026-04-06 08:54:46.973	t
276	282	4	sgculturepass:662950	2026-04-06 08:54:46.974	t
270	276	4	sgculturepass:149958	2026-04-06 08:54:46.967	t
186	192	4	sgculturepass:titan0626	2026-04-06 08:54:46.869	t
190	196	4	sgculturepass:633383	2026-04-06 08:54:46.875	t
231	237	4	sgculturepass:297493	2026-04-06 08:54:46.926	t
209	215	4	sgculturepass:188419	2026-04-06 08:54:46.897	t
271	277	4	sgculturepass:plu5zwrw8	2026-04-06 08:54:46.969	t
193	199	4	sgculturepass:YOT2624-1	2026-04-06 08:54:46.879	t
230	236	4	sgculturepass:297492	2026-04-06 08:54:46.926	t
232	238	4	sgculturepass:501109	2026-04-06 08:54:46.927	t
194	200	4	sgculturepass:595567	2026-04-06 08:54:46.88	t
195	201	4	sgculturepass:625707	2026-04-06 08:54:46.881	t
196	202	4	sgculturepass:659311	2026-04-06 08:54:46.882	t
197	203	4	sgculturepass:633356	2026-04-06 08:54:46.883	t
199	205	4	sgculturepass:599907	2026-04-06 08:54:46.885	t
200	206	4	sgculturepass:pizz0626	2026-04-06 08:54:46.887	t
204	210	4	sgculturepass:BALESTIR	2026-04-06 08:54:46.891	t
206	212	4	sgculturepass:351142	2026-04-06 08:54:46.893	t
191	197	4	sgculturepass:593229	2026-04-06 08:54:46.877	t
208	214	4	sgculturepass:pixar0626	2026-04-06 08:54:46.896	t
269	275	4	sgculturepass:sarong0826	2026-04-06 08:54:46.966	t
211	217	4	sgculturepass:600909	2026-04-06 08:54:46.899	t
207	213	4	sgculturepass:PPHTRAIL	2026-04-06 08:54:46.894	t
244	250	4	sgculturepass:ssost2526	2026-04-06 08:54:46.939	t
213	219	4	sgculturepass:lite_botanicalblueprintws0126	2026-04-06 08:54:46.903	t
214	220	4	sgculturepass:275113	2026-04-06 08:54:46.904	t
216	222	4	sgculturepass:619864	2026-04-06 08:54:46.911	t
205	211	4	sgculturepass:564717	2026-04-06 08:54:46.892	t
217	223	4	sgculturepass:619854	2026-04-06 08:54:46.912	t
218	224	4	sgculturepass:619840	2026-04-06 08:54:46.913	t
219	225	4	sgculturepass:pmdj9qw3o	2026-04-06 08:54:46.914	t
220	226	4	sgculturepass:p0zt1oeom	2026-04-06 08:54:46.915	t
222	228	4	sgculturepass:pc4k8j0om	2026-04-06 08:54:46.918	t
243	249	4	sgculturepass:lite_peranakanculturekebaya1928	2026-04-06 08:54:46.938	t
223	229	4	sgculturepass:627242	2026-04-06 08:54:46.919	t
224	230	4	sgculturepass:627937	2026-04-06 08:54:46.92	t
227	233	4	sgculturepass:302303	2026-04-06 08:54:46.922	t
221	227	4	sgculturepass:prrgkr7dp	2026-04-06 08:54:46.916	t
242	248	4	sgculturepass:561220	2026-04-06 08:54:46.937	t
228	234	4	sgculturepass:298994	2026-04-06 08:54:46.923	t
229	235	4	sgculturepass:297494	2026-04-06 08:54:46.924	t
233	239	4	sgculturepass:116485	2026-04-06 08:54:46.928	t
215	221	4	sgculturepass:SHCHURCH	2026-04-06 08:54:46.91	t
257	263	4	sgculturepass:lite_mountainscape1	2026-04-06 08:54:46.955	t
210	216	4	sgculturepass:593214	2026-04-06 08:54:46.898	t
235	241	4	sgculturepass:NEONSIGN	2026-04-06 08:54:46.93	t
238	244	4	sgculturepass:pksqfqcjq	2026-04-06 08:54:46.933	t
237	243	4	sgculturepass:ply4wico2	2026-04-06 08:54:46.932	t
187	193	4	sgculturepass:321412	2026-04-06 08:54:46.871	t
1	7	4	sgculturepass:donadss0426	2026-04-04 03:04:13.364	f
282	288	4	sgculturepass:605082	2026-04-06 06:51:26.082	f
283	289	4	sgculturepass:586215	2026-04-01 03:21:01.239	f
284	290	4	sgculturepass:moodforlove1026	2026-04-01 03:21:01.24	f
301	307	4	sgculturepass:lite_vacdigitalart3	2026-04-04 03:04:12.931	f
304	310	4	sgculturepass:W8SRT025	2026-04-04 03:04:12.94	f
287	293	4	sgculturepass:TPIACTOR	2026-04-01 03:21:01.242	f
288	294	4	sgculturepass:TPIGG025	2026-04-01 03:21:01.243	f
289	295	4	sgculturepass:TPIGGT25	2026-04-01 03:21:01.244	f
290	296	4	sgculturepass:289258	2026-04-01 03:21:01.245	f
291	297	4	sgculturepass:lite_paintabloom123	2026-04-01 03:21:01.246	f
293	299	4	sgculturepass:pj2po3d9k	2026-04-01 03:21:01.247	f
294	300	4	sgculturepass:pfxalmchx	2026-04-01 03:21:01.248	f
295	301	4	sgculturepass:pg8q9k64t	2026-04-01 03:21:01.249	f
296	302	4	sgculturepass:656664	2026-04-01 03:21:01.25	f
297	303	4	sgculturepass:632396	2026-04-01 03:21:01.251	f
298	304	4	sgculturepass:292669	2026-04-01 03:21:01.251	f
299	305	4	sgculturepass:607968	2026-04-01 03:21:01.252	f
90	96	4	sgculturepass:574799	2026-04-06 08:54:46.74	t
106	112	4	sgculturepass:655278	2026-04-06 08:54:46.759	t
135	141	4	sgculturepass:donanjc0526	2026-04-06 08:54:46.793	t
136	142	4	sgculturepass:donatss0526	2026-04-06 08:54:46.794	t
146	152	4	sgculturepass:lite_caricature2026apr	2026-04-06 08:54:46.814	t
173	179	4	sgculturepass:myles0526	2026-04-06 08:54:46.853	t
203	209	4	sgculturepass:lite_creativestonesealcarving1	2026-04-06 08:54:46.89	t
212	218	4	sgculturepass:lite_djworkshopmodjs1	2026-04-06 08:54:46.9	t
236	242	4	sgculturepass:574105	2026-04-06 08:54:46.931	t
254	260	4	sgculturepass:lite_dragonkilnpottery1	2026-04-06 08:54:46.952	t
278	284	4	sgculturepass:lite_lanternpainting09	2026-04-06 08:54:46.976	t
280	286	4	sgculturepass:lite_thearthaus1	2026-04-06 08:54:46.977	t
306	312	4	sgculturepass:lite_abstractionandtextureworkshop2	2026-04-04 03:04:12.949	f
302	308	4	sgculturepass:lite_jassspotlight202602	2026-04-04 03:04:12.933	f
305	311	4	sgculturepass:550938	2026-04-04 03:04:12.945	f
185	191	4	sgculturepass:lite_nationalgallerywatercolour1	2026-04-06 08:54:46.868	t
42	48	4	sgculturepass:LJTM2026	2026-04-06 08:54:46.681	t
303	309	4	sgculturepass:rachm1125	2026-04-04 03:04:12.936	f
307	313	4	sgculturepass:290000	2026-04-04 03:04:12.95	f
61	67	4	sgculturepass:lite_tgpstudiovisit0702	2026-04-06 08:54:46.71	t
21	27	4	sgculturepass:pgkl0n6ox	2026-04-06 08:54:46.647	t
308	314	4	sgculturepass:1CVDIF25	2026-04-04 03:04:12.952	f
309	315	4	sgculturepass:coppelia0326	2026-04-04 03:04:12.953	f
310	316	4	sgculturepass:purity0126	2026-04-04 03:04:12.955	f
311	317	4	sgculturepass:PMTDD925	2026-04-04 03:04:12.957	f
312	318	4	sgculturepass:web0326	2026-04-04 03:04:12.958	f
313	319	4	sgculturepass:189617	2026-04-04 03:04:12.959	f
314	320	4	sgculturepass:p2pgphtr4	2026-04-04 03:04:12.961	f
316	322	4	sgculturepass:lite_voiceofagen25	2026-04-04 03:04:12.967	f
317	323	4	sgculturepass:p5oyb9duw	2026-04-04 03:04:12.969	f
318	324	4	sgculturepass:545104	2026-04-04 03:04:12.971	f
319	325	4	sgculturepass:594452	2026-04-04 03:04:12.973	f
320	326	4	sgculturepass:SOT2607-1a	2026-04-04 03:04:12.975	f
321	327	4	sgculturepass:577742	2026-04-04 03:04:12.976	f
322	328	4	sgculturepass:namhwa0925	2026-04-04 03:04:12.978	f
323	329	4	sgculturepass:lite_filmstroll01	2026-04-04 03:04:12.981	f
324	330	4	sgculturepass:namhwa1225	2026-04-04 03:04:12.983	f
325	331	4	sgculturepass:stpi0126	2026-04-04 03:04:12.984	f
326	332	4	sgculturepass:278637	2026-04-04 03:04:12.986	f
327	333	4	sgculturepass:sgiff2025-amoeba	2026-04-04 03:04:12.988	f
328	334	4	sgculturepass:syndrome0825	2026-04-04 03:04:12.989	f
329	335	4	sgculturepass:CONTNUUM	2026-04-04 03:04:12.991	f
330	336	4	sgculturepass:564653	2026-04-04 03:04:12.994	f
331	337	4	sgculturepass:8POINTE4	2026-04-04 03:04:12.997	f
332	338	4	sgculturepass:405254	2026-04-04 03:04:13.005	f
334	340	4	sgculturepass:crossover1225	2026-04-04 03:04:13.01	f
127	133	4	sgculturepass:633415	2026-04-06 08:54:46.783	t
335	341	4	sgculturepass:lite_abstractpainting3	2026-04-04 03:04:13.011	f
336	342	4	sgculturepass:545415	2026-04-04 03:04:13.013	f
337	343	4	sgculturepass:SRTFRPMP	2026-04-04 03:04:13.017	f
338	344	4	sgculturepass:p7ysmvxsf	2026-04-04 03:04:13.02	f
339	345	4	sgculturepass:p7futsy1f	2026-04-04 03:04:13.023	f
340	346	4	sgculturepass:riding1225	2026-04-04 03:04:13.024	f
341	347	4	sgculturepass:1P26C1AA	2026-04-04 03:04:13.026	f
343	349	4	sgculturepass:FALL2025	2026-04-04 03:04:13.029	f
344	350	4	sgculturepass:EXT2604-1b	2026-04-04 03:04:13.032	f
345	351	4	sgculturepass:302315	2026-04-04 03:04:13.034	f
346	352	4	sgculturepass:lite_rhbr2026	2026-04-04 03:04:13.037	f
347	353	4	sgculturepass:lite_drawingcollagenature3	2026-04-04 03:04:13.042	f
348	354	4	sgculturepass:563110	2026-04-04 03:04:13.045	f
349	355	4	sgculturepass:SOT2602-2	2026-04-04 03:04:13.057	f
350	356	4	sgculturepass:JOYFULME	2026-04-04 03:04:13.059	f
351	357	4	sgculturepass:SWF25T52	2026-04-04 03:04:13.06	f
281	287	4	sgculturepass:604433	2026-04-06 06:51:26.081	f
292	298	4	sgculturepass:168378	2026-04-04 03:04:13.138	f
286	292	4	sgculturepass:pl48rqec2	2026-04-04 03:04:13.196	f
285	291	4	sgculturepass:621771	2026-04-04 03:04:13.332	f
333	339	4	sgculturepass:564325	2026-04-06 08:54:46.707	t
279	285	4	sgculturepass:lite_thearthaus2	2026-04-06 08:54:46.977	t
80	86	4	sgculturepass:lite_believermusicguitarcajon0256feb2026	2026-04-06 08:54:46.728	t
358	364	4	sgculturepass:QUWWA261	2026-04-04 03:04:13.073	f
359	365	4	sgculturepass:276905	2026-04-04 03:04:13.075	f
360	366	4	sgculturepass:SOT2538-2	2026-04-04 03:04:13.079	f
361	367	4	sgculturepass:lite_bonsaitraditionsnov2025	2026-04-04 03:04:13.083	f
362	368	4	sgculturepass:music1025	2026-04-04 03:04:13.084	f
363	369	4	sgculturepass:sbc1125	2026-04-04 03:04:13.085	f
364	370	4	sgculturepass:12ANCECP	2026-04-04 03:04:13.089	f
365	371	4	sgculturepass:SWF25T21	2026-04-04 03:04:13.09	f
366	372	4	sgculturepass:SOFTARCH	2026-04-04 03:04:13.092	f
367	373	4	sgculturepass:SWF25T24	2026-04-04 03:04:13.093	f
369	375	4	sgculturepass:pez948qul	2026-04-04 03:04:13.101	f
370	376	4	sgculturepass:1P26C1OP	2026-04-04 03:04:13.102	f
371	377	4	sgculturepass:TROUBADO	2026-04-04 03:04:13.105	f
372	378	4	sgculturepass:VN180125	2026-04-04 03:04:13.106	f
373	379	4	sgculturepass:SWF25T35	2026-04-04 03:04:13.107	f
374	380	4	sgculturepass:lite_7wondersofbigbigworld	2026-04-04 03:04:13.109	f
375	381	4	sgculturepass:has0925	2026-04-04 03:04:13.113	f
376	382	4	sgculturepass:LIFE2025	2026-04-04 03:04:13.115	f
377	383	4	sgculturepass:cosmic1125	2026-04-04 03:04:13.117	f
379	385	4	sgculturepass:pbbucftml	2026-04-04 03:04:13.12	f
378	384	4	sgculturepass:lite_geylangheritage001	2026-04-06 08:54:46.902	t
380	386	4	sgculturepass:570360	2026-04-04 03:04:13.123	f
381	387	4	sgculturepass:lite_ripplesoftime2025	2026-04-04 03:04:13.124	f
382	388	4	sgculturepass:302322	2026-04-04 03:04:13.126	f
383	389	4	sgculturepass:SOT2550-1a	2026-04-04 03:04:13.128	f
384	390	4	sgculturepass:jazzjourney0326	2026-04-04 03:04:13.129	f
386	392	4	sgculturepass:piorv624u	2026-04-04 03:04:13.14	f
385	391	4	sgculturepass:UVK786CE	2026-04-06 08:54:46.638	t
387	393	4	sgculturepass:271967	2026-04-04 03:04:13.141	f
389	395	4	sgculturepass:574814	2026-04-04 03:04:13.145	f
391	397	4	sgculturepass:585392	2026-04-04 03:04:13.148	f
390	396	4	sgculturepass:SLOMO605	2026-04-06 08:54:46.755	t
392	398	4	sgculturepass:SOT2610-2	2026-04-04 03:04:13.149	f
393	399	4	sgculturepass:TAMAI025	2026-04-04 03:04:13.154	f
394	400	4	sgculturepass:sgiff2025-at-home-with-work	2026-04-04 03:04:13.156	f
395	401	4	sgculturepass:SWF25T56	2026-04-04 03:04:13.157	f
396	402	4	sgculturepass:570933	2026-04-04 03:04:13.159	f
397	403	4	sgculturepass:lite_pinocchio0925	2026-04-04 03:04:13.162	f
398	404	4	sgculturepass:rave0326	2026-04-04 03:04:13.164	f
399	405	4	sgculturepass:lite_balloonsplatterart2025	2026-04-04 03:04:13.166	f
400	406	4	sgculturepass:lite_mazutour2025	2026-04-04 03:04:13.167	f
401	407	4	sgculturepass:4P26C1OP	2026-04-04 03:04:13.17	f
402	408	4	sgculturepass:lite_bookbinding02	2026-04-04 03:04:13.171	f
403	409	4	sgculturepass:grow1125	2026-04-04 03:04:13.177	f
404	410	4	sgculturepass:pzdnf90f8	2026-04-04 03:04:13.178	f
405	411	4	sgculturepass:W4SRT025	2026-04-04 03:04:13.18	f
406	412	4	sgculturepass:W6SRT025	2026-04-04 03:04:13.183	f
407	413	4	sgculturepass:sgiff2025-sandbox	2026-04-04 03:04:13.186	f
408	414	4	sgculturepass:SOT2537-1a	2026-04-04 03:04:13.188	f
409	415	4	sgculturepass:TDS25W02	2026-04-04 03:04:13.189	f
411	417	4	sgculturepass:DIVORCEP	2026-04-04 03:04:13.192	f
412	418	4	sgculturepass:550244	2026-04-04 03:04:13.193	f
413	419	4	sgculturepass:SWF25R03	2026-04-04 03:04:13.195	f
414	420	4	sgculturepass:sgiff2025-a-useful-ghost	2026-04-04 03:04:13.197	f
415	421	4	sgculturepass:rach0126	2026-04-04 03:04:13.2	f
416	422	4	sgculturepass:lite_blendofcultures2025	2026-04-04 03:04:13.202	f
417	423	4	sgculturepass:291895	2026-04-04 03:04:13.203	f
418	424	4	sgculturepass:lite_sealcarving26	2026-04-04 03:04:13.204	f
419	425	4	sgculturepass:557540	2026-04-04 03:04:13.207	f
420	426	4	sgculturepass:lite_nksfestival25	2026-04-04 03:04:13.209	f
421	427	4	sgculturepass:9223210860765	2026-04-04 03:04:13.211	f
422	428	4	sgculturepass:ARTSG26V	2026-04-04 03:04:13.212	f
423	429	4	sgculturepass:pavona1125	2026-04-04 03:04:13.213	f
424	430	4	sgculturepass:SWF25T01	2026-04-04 03:04:13.215	f
425	431	4	sgculturepass:hits1025	2026-04-04 03:04:13.218	f
426	432	4	sgculturepass:amara0925	2026-04-04 03:04:13.219	f
427	433	4	sgculturepass:lite_bloomingtogether2	2026-04-04 03:04:13.22	f
428	434	4	sgculturepass:lite_jomlaunchparty3	2026-04-04 03:04:13.222	f
429	435	4	sgculturepass:lite_utbt2025	2026-04-04 03:04:13.223	f
430	436	4	sgculturepass:cmat0126	2026-04-04 03:04:13.227	f
431	437	4	sgculturepass:snyco1225	2026-04-04 03:04:13.228	f
432	438	4	sgculturepass:mirror1225	2026-04-04 03:04:13.233	f
433	439	4	sgculturepass:p2yrl	2026-04-04 03:04:13.234	f
434	440	4	sgculturepass:hhc0925	2026-04-04 03:04:13.237	f
435	441	4	sgculturepass:pthaf	2026-04-04 03:04:13.238	f
437	443	4	sgculturepass:jazzkids0326	2026-04-04 03:04:13.241	f
438	444	4	sgculturepass:echoes1125	2026-04-04 03:04:13.242	f
439	445	4	sgculturepass:p595vp2a2	2026-04-04 03:04:13.244	f
440	446	4	sgculturepass:opera1025	2026-04-04 03:04:13.248	f
441	447	4	sgculturepass:SWF25T58	2026-04-04 03:04:13.25	f
442	448	4	sgculturepass:namhwa0326	2026-04-04 03:04:13.252	f
443	449	4	sgculturepass:hainan1225	2026-04-04 03:04:13.256	f
444	450	4	sgculturepass:SOT2603-1	2026-04-04 03:04:13.258	f
354	360	4	sgculturepass:574288	2026-04-04 03:04:13.065	f
357	363	4	sgculturepass:SRIMAHA9	2026-04-04 03:04:13.071	f
353	359	4	sgculturepass:VOICEOFH	2026-04-06 08:54:46.765	t
300	306	4	sgculturepass:p3kznys5d	2026-04-04 03:04:13.067	f
355	361	4	sgculturepass:EXT2604-1a	2026-04-04 03:04:13.068	f
356	362	4	sgculturepass:669055	2026-04-04 03:04:13.07	f
451	457	4	sgculturepass:journey1025	2026-04-04 03:04:13.273	f
452	458	4	sgculturepass:592095	2026-04-04 03:04:13.274	f
453	459	4	sgculturepass:544057	2026-04-04 03:04:13.276	f
454	460	4	sgculturepass:SWF25FP1	2026-04-04 03:04:13.277	f
456	462	4	sgculturepass:lite_kuehandpuff1	2026-04-04 03:04:13.281	f
520	526	5	eventbrite:1983237757520	2026-04-04 14:42:40.942	f
457	463	4	sgculturepass:lite_watercolourpaintingfeb26	2026-04-04 03:04:13.282	f
459	465	4	sgculturepass:lite_jrawingwithjagua1	2026-04-04 03:04:13.288	f
521	527	5	eventbrite:1986079674771	2026-04-04 03:07:25.393	f
460	466	4	sgculturepass:SWF25T25	2026-04-04 03:04:13.289	f
461	467	4	sgculturepass:pa4zebbxq	2026-04-04 03:04:13.291	f
462	468	4	sgculturepass:cinderella1225	2026-04-04 03:04:13.292	f
463	469	4	sgculturepass:573690	2026-04-04 03:04:13.293	f
464	470	4	sgculturepass:SB2025P1	2026-04-04 03:04:13.295	f
465	471	4	sgculturepass:lite_hawparvillaphotowalk1	2026-04-04 03:04:13.3	f
466	472	4	sgculturepass:lite_20251101chinesecomicdoodlingworkshop	2026-04-04 03:04:13.301	f
467	473	4	sgculturepass:289330	2026-04-04 03:04:13.303	f
468	474	4	sgculturepass:570340	2026-04-04 03:04:13.304	f
469	475	4	sgculturepass:pfzkbxfza	2026-04-04 03:04:13.305	f
470	476	4	sgculturepass:CLUETSCS	2026-04-04 03:04:13.308	f
471	477	4	sgculturepass:moon1025	2026-04-04 03:04:13.309	f
472	478	4	sgculturepass:teochew1125	2026-04-04 03:04:13.311	f
473	479	4	sgculturepass:py64mgj3q	2026-04-04 03:04:13.312	f
474	480	4	sgculturepass:9160907784413	2026-04-04 03:04:13.314	f
475	481	4	sgculturepass:odyssey1125	2026-04-04 03:04:13.315	f
476	482	4	sgculturepass:lite_majulahsingapurawiththeurbanistsingapore2	2026-04-04 03:04:13.316	f
477	483	4	sgculturepass:SOT2610-1a	2026-04-04 03:04:13.318	f
519	525	4	sgculturepass:PMTTNN26	2026-04-04 03:04:13.32	f
480	486	4	sgculturepass:275386	2026-04-04 03:04:13.324	f
481	487	4	sgculturepass:EXT2604-1c	2026-04-04 03:04:13.325	f
482	488	4	sgculturepass:289351	2026-04-04 03:04:13.327	f
483	489	4	sgculturepass:lite_chambermusic2610	2026-04-04 03:04:13.328	f
484	490	4	sgculturepass:290009	2026-04-04 03:04:13.331	f
485	491	4	sgculturepass:congyu0226	2026-04-04 03:04:13.334	f
486	492	4	sgculturepass:576604	2026-04-04 03:04:13.338	f
487	493	4	sgculturepass:9211267776733	2026-04-04 03:04:13.339	f
488	494	4	sgculturepass:lite_vaclifeinanaiera15a	2026-04-04 03:04:13.341	f
489	495	4	sgculturepass:lite_armenianstsketchwalk11	2026-04-04 03:04:13.343	f
490	496	4	sgculturepass:275381	2026-04-04 03:04:13.346	f
491	497	4	sgculturepass:SOT2606-2a	2026-04-04 03:04:13.348	f
492	498	4	sgculturepass:EOYF2025	2026-04-04 03:04:13.349	f
493	499	4	sgculturepass:278644	2026-04-04 03:04:13.351	f
494	500	4	sgculturepass:SWF25T29	2026-04-04 03:04:13.352	f
495	501	4	sgculturepass:RESO2026	2026-04-04 03:04:13.355	f
496	502	4	sgculturepass:lkc2015	2026-04-04 03:04:13.356	f
497	503	4	sgculturepass:lite_smathepeoplesgraphicscore2026	2026-04-04 03:04:13.363	f
498	504	4	sgculturepass:SWF25T51	2026-04-04 03:04:13.365	f
499	505	4	sgculturepass:lite_urbansketching12	2026-04-04 03:04:13.367	f
500	506	4	sgculturepass:292030	2026-04-04 03:04:13.371	f
501	507	4	sgculturepass:560605	2026-04-04 03:04:13.372	f
502	508	4	sgculturepass:lite_calligraphy25	2026-04-04 03:04:13.374	f
503	509	4	sgculturepass:psecmoi6n	2026-04-04 03:04:13.375	f
504	510	4	sgculturepass:SFF26A04	2026-04-04 03:04:13.376	f
505	511	4	sgculturepass:plucked0226	2026-04-04 03:04:13.378	f
506	512	4	sgculturepass:lite_collagewithjoannamaneckji1110	2026-04-04 03:04:13.379	f
507	513	4	sgculturepass:269915	2026-04-04 03:04:13.38	f
508	514	4	sgculturepass:556255	2026-04-04 03:04:13.383	f
510	516	4	sgculturepass:sgiff2025-sg-panorama-short-3	2026-04-04 03:04:13.393	f
458	464	4	sgculturepass:cello0726	2026-04-06 08:54:46.951	t
511	517	4	sgculturepass:cmat1025	2026-04-04 03:04:13.395	f
512	518	4	sgculturepass:571771	2026-04-04 03:04:13.397	f
513	519	4	sgculturepass:573221	2026-04-04 03:04:13.398	f
514	520	4	sgculturepass:AVATAR25	2026-04-04 03:04:13.401	f
315	321	4	sgculturepass:lite_otw2025graffitisketching	2026-04-04 03:04:12.965	f
516	522	4	sgculturepass:551131	2026-04-03 03:16:38.93	f
517	523	4	sgculturepass:NUTCRCKR	2026-04-03 03:16:38.932	f
523	529	5	eventbrite:1983329737635	2026-04-06 08:57:29.132	f
515	521	4	sgculturepass:pg9d1	2026-04-03 03:16:38.928	f
518	524	4	sgculturepass:woven0326	2026-04-04 03:04:13.051	f
388	394	4	sgculturepass:lite_acrylicorchird01	2026-04-04 03:04:13.142	f
410	416	4	sgculturepass:jazzfireside0326	2026-04-04 03:04:13.19	f
436	442	4	sgculturepass:SWF25T57	2026-04-04 03:04:13.239	f
445	451	4	sgculturepass:ymcc0925	2026-04-04 03:04:13.259	f
447	453	4	sgculturepass:572649	2026-04-04 03:04:13.262	f
525	531	5	eventbrite:1984749029776	2026-04-06 08:57:29.135	f
448	454	4	sgculturepass:lite_peranakanshophousepaintingnov25	2026-04-04 03:04:13.264	f
449	455	4	sgculturepass:276904	2026-04-04 03:04:13.266	f
522	528	5	eventbrite:1984288313762	2026-04-06 08:57:29.13	f
478	484	4	sgculturepass:burp0226	2026-04-04 03:04:13.321	f
455	461	4	sgculturepass:673833	2026-04-06 08:54:46.747	t
479	485	4	sgculturepass:3P26C1AA	2026-04-04 03:04:13.323	f
368	374	4	sgculturepass:2P26C1OP	2026-04-04 03:04:13.098	f
524	530	5	eventbrite:1343395083859	2026-04-06 08:57:29.134	f
509	515	4	sgculturepass:gabriel0526	2026-04-06 08:54:46.78	t
342	348	4	sgculturepass:623256	2026-04-06 08:54:46.979	t
526	532	5	eventbrite:1768137680399	2026-04-06 08:57:29.138	f
446	452	4	sgculturepass:556102	2026-04-06 08:54:46.672	t
352	358	4	sgculturepass:p3rw9kowv	2026-04-06 08:54:46.981	t
450	456	4	sgculturepass:9273245434077	2026-04-04 03:04:13.272	f
528	534	5	eventbrite:1985976954532	2026-04-04 03:07:25.419	f
576	582	5	eventbrite:1356222651459	2026-04-06 08:57:29.222	f
546	552	5	eventbrite:1985287347900	2026-04-05 08:03:09.887	f
535	541	5	eventbrite:1983928293933	2026-04-04 14:42:41.004	f
548	554	5	eventbrite:1984740195352	2026-04-04 03:07:25.476	f
562	568	5	eventbrite:1977376344877	2026-04-06 08:57:29.201	f
575	581	5	eventbrite:1985557904141	2026-04-04 03:07:25.539	f
539	545	5	eventbrite:1984116857933	2026-04-05 01:46:01.125	f
538	544	5	eventbrite:1984295698851	2026-04-05 09:21:53.501	f
587	593	4	sgculturepass:lite_woonleng2026tanglinmall	2026-04-06 08:54:46.789	t
589	595	4	sgculturepass:ce2026c	2026-04-06 08:54:46.847	t
541	547	5	eventbrite:1982340268105	2026-04-04 14:42:41.03	f
551	557	5	eventbrite:1983593671067	2026-04-06 08:57:29.18	f
590	596	4	sgculturepass:OCAE2026	2026-04-06 08:54:46.849	t
550	556	5	eventbrite:1985662496981	2026-04-05 15:03:01.332	f
581	587	5	eventbrite:1736256442759	2026-04-06 08:57:29.228	f
567	573	5	eventbrite:1983054382039	2026-04-06 08:57:29.209	f
555	561	5	eventbrite:1980533346554	2026-04-06 08:57:29.19	f
556	562	5	eventbrite:1982011389420	2026-04-06 08:57:29.191	f
540	546	5	eventbrite:1978958486104	2026-04-06 08:57:29.156	f
604	610	5	eventbrite:1978156011882	2026-04-06 06:54:10.918	f
577	583	5	eventbrite:1981584206705	2026-04-06 08:57:29.223	f
607	613	5	eventbrite:1985997004502	2026-04-05 14:17:54.71	f
591	597	4	sgculturepass:kat0526	2026-04-06 08:54:46.852	t
552	558	5	eventbrite:1983598553671	2026-04-06 08:57:29.185	f
592	598	4	sgculturepass:ce2026d	2026-04-06 08:54:46.874	t
601	607	5	eventbrite:858399364607	2026-04-05 14:17:54.672	f
558	564	5	eventbrite:1983934257771	2026-04-05 15:03:01.354	f
593	599	4	sgculturepass:ELSVE026	2026-04-06 08:54:46.888	t
563	569	5	eventbrite:1983591101381	2026-04-06 08:57:29.203	f
584	590	4	sgculturepass:echoes0426	2026-04-06 08:54:46.693	t
557	563	5	eventbrite:1710830412819	2026-04-06 08:57:29.193	f
569	575	5	eventbrite:1983509988771	2026-04-06 08:57:29.154	f
543	549	5	eventbrite:1983924664076	2026-04-06 08:57:29.164	f
570	576	5	eventbrite:1981843817207	2026-04-06 08:57:29.213	f
545	551	5	eventbrite:1980629324627	2026-04-06 08:57:29.167	f
553	559	5	eventbrite:1982944067084	2026-04-06 08:57:29.187	f
585	591	4	sgculturepass:lite_singapOriverpostcardsketching1	2026-04-05 15:00:36.854	f
603	609	5	eventbrite:1982962227402	2026-04-06 06:54:10.916	f
574	580	5	eventbrite:1984222569118	2026-04-06 08:57:29.219	f
594	600	4	sgculturepass:lite_paletteknifemay01	2026-04-06 08:54:46.901	t
542	548	5	eventbrite:1983819419286	2026-04-06 08:57:29.162	f
527	533	5	eventbrite:1980046031983	2026-04-06 08:57:29.14	f
572	578	5	eventbrite:1979207653370	2026-04-06 08:57:29.216	f
600	606	5	eventbrite:1984594414317	2026-04-05 04:40:26.441	f
565	571	5	eventbrite:1982753610423	2026-04-06 08:57:29.206	f
547	553	5	eventbrite:1979948381909	2026-04-06 06:54:10.963	f
537	543	5	eventbrite:1982670995319	2026-04-05 14:17:54.685	f
595	601	4	sgculturepass:lite_singaporefinancialheart001	2026-04-06 08:54:46.909	t
578	584	5	eventbrite:1979836119128	2026-04-06 08:57:29.225	f
568	574	5	eventbrite:1983888007435	2026-04-06 08:57:29.21	f
573	579	5	eventbrite:1979923993964	2026-04-06 08:57:29.217	f
596	602	4	sgculturepass:651959	2026-04-06 08:54:46.94	t
609	615	5	eventbrite:1985145231827	2026-04-05 09:21:53.525	f
561	567	5	eventbrite:1982868826036	2026-04-06 08:57:29.198	f
560	566	5	eventbrite:1982655347516	2026-04-06 08:57:29.196	f
597	603	4	sgculturepass:651978	2026-04-06 08:54:46.941	t
605	611	5	eventbrite:1976738810996	2026-04-06 06:54:10.921	f
598	604	4	sgculturepass:wagner0926	2026-04-06 08:54:46.968	t
602	608	5	eventbrite:1984112810828	2026-04-06 06:54:10.908	f
529	535	5	eventbrite:1985041870671	2026-04-06 08:57:29.141	f
566	572	5	eventbrite:1981282714935	2026-04-06 08:57:29.207	f
531	537	5	eventbrite:1979557060456	2026-04-06 08:57:29.146	f
564	570	5	eventbrite:1982646340576	2026-04-06 08:57:29.204	f
588	594	4	sgculturepass:lite_nytmari1	2026-04-06 08:54:46.796	t
606	612	5	eventbrite:812165377507	2026-04-06 06:54:10.929	f
599	605	5	eventbrite:1985566580091	2026-04-05 12:14:56.874	f
554	560	5	eventbrite:1975080088713	2026-04-06 08:57:29.188	f
608	614	5	eventbrite:1984745295607	2026-04-06 08:57:29.172	f
549	555	5	eventbrite:1986378523636	2026-04-06 08:57:29.179	f
571	577	5	eventbrite:1983769678510	2026-04-06 08:57:29.215	f
536	542	5	eventbrite:1984368150556	2026-04-04 07:13:18.69	f
579	585	5	eventbrite:1981980190102	2026-04-06 08:57:29.152	f
610	616	5	eventbrite:1985557971342	2026-04-04 07:13:18.795	f
534	540	5	eventbrite:1980441451694	2026-04-04 14:42:41	f
530	536	5	eventbrite:1986200124038	2026-04-06 08:57:29.143	f
544	550	5	eventbrite:1981390566522	2026-04-06 08:57:29.165	f
559	565	5	eventbrite:1980606198456	2026-04-06 08:57:29.195	f
533	539	5	eventbrite:1983659757734	2026-04-06 08:57:29.149	f
580	586	5	eventbrite:1982106702504	2026-04-06 08:57:29.157	f
582	588	4	sgculturepass:663545	2026-04-06 08:54:46.673	t
586	592	4	sgculturepass:ce2026a	2026-04-06 08:54:46.788	t
654	660	7	kallang:daniel-caesar-son-spergy-tour-singapore	2026-04-06 12:02:06.228	t
655	661	7	kallang:laufey-matter-time-tour-singapore	2026-04-06 12:02:06.229	t
656	662	7	kallang:gem-i-am-gloria-world-tour-20-singapore	2026-04-06 12:02:06.231	t
657	663	7	kallang:ele-yan-momentn-2026-world-tour-singapore	2026-04-06 12:02:06.232	t
658	664	7	kallang:unlabelled-run-2026	2026-04-06 12:02:06.234	t
659	665	7	kallang:2026-i-dle-world-tour-syncopation	2026-04-06 12:02:06.235	t
660	666	7	kallang:xinyao-44th-reunion-concert	2026-04-06 12:02:06.237	t
647	653	7	kallang:george-lam-sally-yeh-we-are-one-world-tour-concert-singapore	2026-04-05 04:40:29.952	f
661	667	7	kallang:singapore-tennis-open-2026	2026-04-06 12:02:06.238	t
662	668	7	kallang:post-malone-presents-big-ass-stadium-world-tour	2026-04-06 12:02:06.239	t
663	669	7	kallang:lany-soft-world-tour	2026-04-06 12:02:06.242	t
664	670	7	kallang:my-chemical-romance-live-singapore-2026	2026-04-06 12:02:06.244	t
532	538	5	eventbrite:1979838497241	2026-04-06 08:57:29.148	f
665	671	7	kallang:guns-n-roses-world-tour-2026	2026-04-06 12:02:06.245	t
693	699	8	esplanade:544762d999634587a94c71cc1b0306a2	2026-04-06 12:02:15.474	t
694	700	8	esplanade:3792946f55ed4267bae6e2fc268ff0b0	2026-04-06 12:02:15.477	t
685	691	8	esplanade:a39eec83189646fdb3c974d5cf607e49	2026-04-06 12:02:15.48	t
686	692	8	esplanade:a5354d375a6a4dcd927422916f5b4e03	2026-04-06 12:02:15.482	t
687	693	8	esplanade:0b40d5c104a046ab82a4bdd00ed3ddcb	2026-04-06 12:02:15.484	t
646	652	7	kallang:fiba-3x3-asia-cup-26	2026-04-05 15:03:03.431	f
688	694	8	esplanade:f8cb9018537e4b869d278a3a9dbad300	2026-04-06 12:02:15.486	t
689	695	8	esplanade:da6fab3183534953843aaef94115477e	2026-04-05 15:03:11.751	f
684	690	8	esplanade:faec4fb5b7b24d57b708c34cc902c5ab	2026-04-05 15:03:11.756	f
690	696	8	esplanade:a3d3df6aba654ced8b106847cbf9dcbe	2026-04-05 15:03:11.76	f
682	688	8	esplanade:493ccc3274f1469985694ce1f39c0575	2026-04-05 15:03:11.765	f
691	697	8	esplanade:9efde3238c324ae9a9cc5939f5c0f3ec	2026-04-05 15:03:11.769	f
645	651	7	kallang:demon-slayer-kimetsu-no-yaiba-total-concentration-exhibition-singapore	2026-04-06 12:02:06.211	t
648	654	7	kallang:eric-chouodyssey-stars-singapore	2026-04-06 12:02:06.214	t
692	698	8	esplanade:41f53db60b294ecdbe6dc8202433626f	2026-04-05 15:03:11.772	f
649	655	7	kallang:fiba3x3-wcq2026	2026-04-06 12:02:06.216	t
680	686	8	esplanade:6d6ce415bf254371b20d07fb2d48f6c0	2026-04-04 14:42:46.363	f
681	687	8	esplanade:c198406424e04fd693565d74db4dbac2	2026-04-04 14:42:46.37	f
667	673	8	esplanade:pesta-raya-malay-festival-of-arts	2026-04-04 07:13:21.766	f
668	674	8	esplanade:a-tapestry-of-sacred-music	2026-04-04 07:13:21.772	f
669	675	8	esplanade:flipside	2026-04-04 07:13:21.777	f
670	676	8	esplanade:mosaic-music-series	2026-04-04 07:13:21.782	f
671	677	8	esplanade:roald-dahls-the-bfg	2026-04-04 07:13:21.787	f
672	678	8	esplanade:sg-culture-pass	2026-04-04 07:13:21.793	f
673	679	8	esplanade:festivals-and-series	2026-04-04 07:13:21.799	f
674	680	8	esplanade:festivals	2026-04-04 07:13:21.806	f
675	681	8	esplanade:series	2026-04-04 07:13:21.813	f
676	682	8	esplanade:free-programmes	2026-04-04 07:13:21.818	f
677	683	8	esplanade:collaborations	2026-04-04 07:13:21.826	f
678	684	5	eventbrite:1951440614409	2026-04-04 14:42:41.012	f
679	685	5	eventbrite:1984211167014	2026-04-04 14:42:41.177	f
650	656	7	kallang:day6-10th-anniversary-tour-singapore	2026-04-06 12:02:06.219	t
651	657	7	kallang:hwa-wheel-walk-or-jog-wwj-2026	2026-04-06 12:02:06.221	t
683	689	8	esplanade:7f521549b87743a5add0ecc9c2253303	2026-04-04 14:42:46.385	f
652	658	7	kallang:2025-26-treasure-tour-pulse-singapore	2026-04-06 12:02:06.224	t
653	659	7	kallang:ive-world-tour-singapore	2026-04-06 12:02:06.226	t
729	735	8	esplanade:72eb72d159b3431a9fd0a262022e60a6	2026-04-06 12:02:15.534	t
730	736	8	esplanade:b496193f40694c31a87af49311aa523b	2026-04-06 12:02:15.535	t
731	737	8	esplanade:3a926be7cac94ea2a3c42d32ebcfc8d3	2026-04-06 12:02:15.536	t
732	738	8	esplanade:eeef809583f5461ca8c516711c0cb416	2026-04-06 12:02:15.538	t
733	739	8	esplanade:466b1cb52eac4ba9b3a2bfa955e3ef89	2026-04-06 12:02:15.539	t
734	740	8	esplanade:af75cb346d2541c8ae5588075258b716	2026-04-06 12:02:15.54	t
735	741	8	esplanade:60d0d369bb2241d79a3e1b0dc02622e6	2026-04-06 12:02:15.541	t
736	742	8	esplanade:65ad8bd69b864ab3a2af9810d8263dc1	2026-04-06 12:02:15.542	t
737	743	8	esplanade:697a863a8e4f435eb8fa6c7f6c57b953	2026-04-06 12:02:15.543	t
739	745	8	esplanade:aa27e6c8154543d6ae9b7e31616dad66	2026-04-06 12:02:15.545	t
740	746	8	esplanade:f0b95de5b557472bad8fb6a1970e4477	2026-04-06 12:02:15.546	t
741	747	8	esplanade:26f88397546f49d2a9ae692834f8a208	2026-04-06 12:02:15.547	t
742	748	8	esplanade:cd17d067696e46eea6e1a296d6d87e8d	2026-04-06 12:02:15.548	t
743	749	8	esplanade:77240e639df04895acf976a1bfe00360	2026-04-06 12:02:15.549	t
744	750	8	esplanade:fc897e3c51b648b0bca25a53003aafb6	2026-04-06 12:02:15.55	t
745	751	8	esplanade:9bf5bd1a54d44ce9bfb8cd7a289faa4d	2026-04-06 12:02:15.551	t
746	752	8	esplanade:d8ec166da61e4e5cadeefb53b3918632	2026-04-06 12:02:15.552	t
747	753	8	esplanade:5303b474cd1c4d798cbb26667b17c2d9	2026-04-06 12:02:15.553	t
748	754	8	esplanade:2d0d6fa31bb64ef8a838b23076fd79a1	2026-04-06 12:02:15.554	t
749	755	8	esplanade:514992ac65fb4678848e8a5257a2533d	2026-04-06 12:02:15.555	t
750	756	8	esplanade:10d4ac7f09fa4cd387b52633dbf89341	2026-04-06 12:02:15.555	t
751	757	8	esplanade:fc46d22ce90140f6a5b37f60e837ee98	2026-04-06 12:02:15.556	t
752	758	8	esplanade:3b591657411d49128218e21629509e26	2026-04-06 12:02:15.557	t
753	759	8	esplanade:f9b2e1f4f2fe48348ac20fbbac6aac80	2026-04-06 12:02:15.559	t
754	760	8	esplanade:64ad274e5bf94c61ac937829339c779b	2026-04-06 12:02:15.56	t
755	761	8	esplanade:22c0f62d5a2c4818abdcddd63df51c63	2026-04-06 12:02:15.561	t
756	762	8	esplanade:a754597fe3a2421283ab9dac89a2ee1b	2026-04-06 12:02:15.562	t
757	763	8	esplanade:c57a488a97364745bb50d4b183e53e34	2026-04-06 12:02:15.563	t
758	764	8	esplanade:36c6cec988174516bb4dc6c1996b65af	2026-04-06 12:02:15.564	t
759	765	8	esplanade:58dc83f38c314ebf90411aab6d7db5fe	2026-04-06 12:02:15.565	t
760	766	8	esplanade:5bc919d6fc344fe18d01f50cbe5a5ca4	2026-04-06 12:02:15.566	t
761	767	8	esplanade:3201477710354900a93a6d926b0afceb	2026-04-06 12:02:15.567	t
762	768	8	esplanade:2e55593d01854d309ad3866b2b936ee5	2026-04-06 12:02:15.568	t
764	770	8	esplanade:6164a93843f64a3c80e02821c22df2ae	2026-04-06 12:02:15.57	t
765	771	8	esplanade:52303a1debc444358c3d87d323d30fc8	2026-04-06 12:02:15.571	t
766	772	8	esplanade:c1a08ea065fc42e498e9fbb581c1ed9f	2026-04-06 12:02:15.571	t
767	773	8	esplanade:f0139225b4c74512a527362af08c71fc	2026-04-06 12:02:15.572	t
768	774	8	esplanade:95a2552efe9e4288adf9ceb676ecbfb5	2026-04-06 12:02:15.573	t
769	775	8	esplanade:8a88fb49f13c4debb761d8f87c51d2bf	2026-04-06 12:02:15.574	t
770	776	8	esplanade:84e09cab4782469ab5221c825205e9a7	2026-04-06 12:02:15.575	t
771	777	8	esplanade:5a3481f176b242e1be818a2b099c1252	2026-04-06 12:02:15.576	t
772	778	8	esplanade:6478df3faa8c44b8a0716de85baf6ce7	2026-04-06 12:02:15.577	t
773	779	8	esplanade:ffb3509fa63c403fa64de01a0c8848ce	2026-04-06 12:02:15.578	t
774	780	8	esplanade:bee488d3d5f140d2b5badd920ad0b633	2026-04-06 12:02:15.579	t
775	781	8	esplanade:fce86090a6c744508bc0f784b8f93069	2026-04-06 12:02:15.58	t
696	702	8	esplanade:e61376c1c9ce4c51a5ca58255a535063	2026-04-06 12:02:15.49	t
697	703	8	esplanade:e8e48c0712ab4ab3a819d9508f5a92eb	2026-04-06 12:02:15.492	t
698	704	8	esplanade:76bdfd319974449e8e85dda3d086d26f	2026-04-06 12:02:15.494	t
699	705	8	esplanade:908f8c4a57a742b584b27fc74e6c9200	2026-04-06 12:02:15.496	t
700	706	8	esplanade:e3a433756813483b9d539fc7b79cff1f	2026-04-06 12:02:15.498	t
701	707	8	esplanade:d10d73bdcaae4eeaa2526c5d41ced74a	2026-04-06 12:02:15.499	t
702	708	8	esplanade:d28c94ad45cf463894621d5e081b2785	2026-04-06 12:02:15.5	t
703	709	8	esplanade:ab0e1dd0eb8e4ae6aa65eebfbf04d9eb	2026-04-06 12:02:15.502	t
704	710	8	esplanade:0b6248a6efd54ed3b0c3c702b9c175f1	2026-04-06 12:02:15.503	t
705	711	8	esplanade:64bb758d54984afdaf9945aa0cb33286	2026-04-06 12:02:15.505	t
706	712	8	esplanade:ff387189a4ce4fbaa6f2617c2b599cc9	2026-04-06 12:02:15.506	t
707	713	8	esplanade:07a15bde00964649b09840991bb06549	2026-04-06 12:02:15.508	t
708	714	8	esplanade:7ca8077a6b6e4d2a97e40f8324301b65	2026-04-06 12:02:15.509	t
709	715	8	esplanade:f90f27cd46ac42a99dae7abf2eeb9525	2026-04-06 12:02:15.51	t
710	716	8	esplanade:c52970dd37204217902fd1cf8922fa60	2026-04-06 12:02:15.511	t
711	717	8	esplanade:82ac98a79092438fb0d843df1edca0ea	2026-04-06 12:02:15.513	t
712	718	8	esplanade:7c99509ed28b46edbb78a398604222ab	2026-04-06 12:02:15.514	t
714	720	8	esplanade:5085bec61c4742cc82088ea561eed90c	2026-04-06 12:02:15.516	t
715	721	8	esplanade:ae882a9a806e417390f59b52e9202772	2026-04-06 12:02:15.518	t
716	722	8	esplanade:7a16d1d3664e47bf9fd222365b6dd121	2026-04-06 12:02:15.519	t
717	723	8	esplanade:02a3fa44d8664c4f9fe8cb715a863d1d	2026-04-06 12:02:15.52	t
718	724	8	esplanade:f030da1fe6b549c5a66f6d65d636a191	2026-04-06 12:02:15.521	t
719	725	8	esplanade:5f89c700bddb4aeb8326c5ee341036a2	2026-04-06 12:02:15.522	t
720	726	8	esplanade:52e68f7aecec4b24bc0c8aacea51c33c	2026-04-06 12:02:15.523	t
721	727	8	esplanade:154eddb9c8cf471cb5f238a4f3aef550	2026-04-06 12:02:15.525	t
722	728	8	esplanade:a61e8305a4a04d44b49bd8b4931ef6aa	2026-04-06 12:02:15.526	t
723	729	8	esplanade:d3e11da211514b248ec0d23e02151fee	2026-04-06 12:02:15.527	t
724	730	8	esplanade:7156cc87afe649cbb1d64649fbc59780	2026-04-06 12:02:15.528	t
725	731	8	esplanade:457252c6773b4156921b653bceaa583b	2026-04-06 12:02:15.529	t
726	732	8	esplanade:175b542d82324058b66c3b6597f18652	2026-04-06 12:02:15.53	t
727	733	8	esplanade:084eaba46f4c46b1b18bed23f8b99009	2026-04-06 12:02:15.532	t
728	734	8	esplanade:703119ad680346b2839d72dd8ecb4b6c	2026-04-06 12:02:15.533	t
806	812	8	esplanade:7c23045d5c6347e78d56c12d991beba7	2026-04-06 12:02:15.603	t
852	858	5	eventbrite:1983777800804	2026-04-06 08:57:29.137	f
834	840	5	eventbrite:1983868965480	2026-04-05 07:28:33.643	f
783	789	8	esplanade:f6626424dc5b4d2482d9cbeaf435df4a	2026-04-06 12:02:15.587	t
836	842	5	eventbrite:812196249847	2026-04-05 08:04:32.821	f
789	795	8	esplanade:46335b6e84794352b18e5e5b67226dec	2026-04-06 12:02:15.592	t
816	822	5	eventbrite:1985652149030	2026-04-05 07:52:01.771	f
788	794	8	esplanade:03d7ba013bce4d46ac7d2094c4e5f8a3	2026-04-06 12:02:15.591	t
840	846	5	eventbrite:1977161564463	2026-04-05 07:52:01.748	f
818	824	5	eventbrite:1985116220052	2026-04-05 01:46:01.184	f
779	785	8	esplanade:cf344ef0601648dfbe975811be33b182	2026-04-06 12:02:15.583	t
803	809	5	eventbrite:1985132743474	2026-04-05 14:17:54.713	f
776	782	8	esplanade:cdb14eff57b54b909589aa1a98ac2431	2026-04-06 12:02:15.581	t
829	835	5	eventbrite:1983230963198	2026-04-05 08:34:22.375	f
838	844	5	eventbrite:1985980010673	2026-04-06 08:57:29.182	f
796	802	8	esplanade:1fc3d5a113aa4dce9fd6a44a41a3659e	2026-04-06 12:02:15.599	t
792	798	8	esplanade:cd548af0a9194db3b1ab92d241f92a40	2026-04-06 12:02:15.595	t
807	813	8	esplanade:fce232750e76440a96176cd35423e34d	2026-04-06 12:02:15.605	t
695	701	8	esplanade:cb84589dfeb2491d8c99dc621d5ef491	2026-04-06 12:02:15.488	t
738	744	8	esplanade:b3f550231b434e039b73a75d11c149da	2026-04-06 12:02:15.544	t
802	808	5	eventbrite:1985882003531	2026-04-05 15:03:01.305	f
837	843	5	eventbrite:1986184455172	2026-04-06 08:57:29.184	f
810	816	5	eventbrite:1288476210029	2026-04-05 14:17:54.674	f
811	817	5	eventbrite:1980904301089	2026-04-05 14:17:54.675	f
820	826	5	eventbrite:1978378258628	2026-04-05 09:21:53.586	f
835	841	5	eventbrite:1983602725148	2026-04-05 08:04:32.82	f
793	799	8	esplanade:e5a91124723848908701d5a12cc5b181	2026-04-06 12:02:15.596	t
782	788	8	esplanade:8519b095d2f14944a2e781478578584f	2026-04-06 12:02:15.586	t
839	845	5	eventbrite:1986296347846	2026-04-05 12:14:56.987	f
777	783	8	esplanade:4d308f108e4a4e619a720f6331cfef9c	2026-04-06 12:02:15.581	t
815	821	5	eventbrite:1984100885158	2026-04-05 03:38:55.776	f
812	818	5	eventbrite:1980100827879	2026-04-05 14:17:54.68	f
797	803	8	esplanade:f1aa180e3a8a4bab9a8e1b814a10f70d	2026-04-06 12:02:15.6	t
798	804	8	esplanade:13bb7f1740b148b59ad0870a9f0f7641	2026-04-06 12:02:15.601	t
821	827	5	eventbrite:1984100756774	2026-04-05 03:38:55.844	f
785	791	8	esplanade:acb4e88241a44e248069f5419d038f1e	2026-04-06 12:02:15.589	t
826	832	5	eventbrite:1826729720769	2026-04-05 04:06:36.279	f
849	855	5	eventbrite:1983152833510	2026-04-05 04:40:26.473	f
791	797	8	esplanade:aeb61a7b83ba4d42b449f4fab5ee6a2a	2026-04-06 12:02:15.594	t
790	796	8	esplanade:90acdf285b7e4db0891f6783223ad418	2026-04-06 12:02:15.593	t
805	811	5	eventbrite:1981070687756	2026-04-05 09:21:53.584	f
794	800	8	esplanade:f95d5be2ee4b45b5bd2b7a534067cb3a	2026-04-06 12:02:15.597	t
763	769	8	esplanade:4da82478b97a487eb289cde7d147e76e	2026-04-06 12:02:15.569	t
799	805	8	esplanade:444eb75548a842469362204fa5638d17	2026-04-06 12:02:15.602	t
780	786	8	esplanade:e2c5f06dfd214a7b9506076414981e98	2026-04-06 12:02:15.584	t
847	853	5	eventbrite:1985788232058	2026-04-05 12:14:56.871	f
850	856	5	eventbrite:1050319332397	2026-04-05 07:52:01.83	f
845	851	5	eventbrite:1986155016119	2026-04-05 07:52:08.227	f
808	814	8	esplanade:866269a931ad4eff9d89f5a7482e8be2	2026-04-06 12:02:15.605	t
824	830	5	eventbrite:1985262181627	2026-04-05 04:22:32.9	f
827	833	5	eventbrite:811249417847	2026-04-05 04:06:28.717	f
817	823	5	eventbrite:1985486183623	2026-04-06 06:54:10.973	f
814	820	5	eventbrite:1978378369961	2026-04-05 09:21:53.505	f
823	829	5	eventbrite:1978115536820	2026-04-05 04:06:28.625	f
57	63	4	sgculturepass:lite_woonleng2025	2026-04-06 08:54:46.703	t
846	852	5	eventbrite:1985909594055	2026-04-06 08:57:29.127	f
801	807	5	eventbrite:1981987450819	2026-04-06 08:57:29.17	f
800	806	5	eventbrite:1985188620604	2026-04-05 08:04:32.763	f
819	825	5	eventbrite:1983604183510	2026-04-05 08:34:22.431	f
813	819	5	eventbrite:1983665702515	2026-04-05 08:34:22.341	f
832	838	5	eventbrite:1983662727617	2026-04-05 08:04:32.757	f
830	836	5	eventbrite:1982420391757	2026-04-06 08:57:29.226	f
795	801	8	esplanade:45da9215518644069d6ec6e19aa181b8	2026-04-06 12:02:15.598	t
781	787	8	esplanade:128ea4d95d324868925e8bc5f7ff8109	2026-04-06 12:02:15.585	t
822	828	5	eventbrite:1986318412843	2026-04-05 04:22:32.855	f
831	837	5	eventbrite:1979111322241	2026-04-06 08:57:29.151	f
809	815	5	eventbrite:1981872809925	2026-04-05 03:12:05.441	f
786	792	8	esplanade:535cae245eff4ef6b5a9cb4ab306916d	2026-04-06 12:02:15.59	t
787	793	8	esplanade:3d81846601be45268a0ad51e6bad55a1	2026-04-06 12:02:15.591	t
842	848	5	eventbrite:1985516649748	2026-04-05 04:22:32.911	f
843	849	5	eventbrite:1977161299671	2026-04-05 07:52:01.832	f
851	857	5	eventbrite:1979908344155	2026-04-05 04:40:26.553	f
848	854	5	eventbrite:1985706577828	2026-04-05 07:52:01.738	f
833	839	5	eventbrite:1971596671719	2026-04-05 08:04:32.764	f
713	719	8	esplanade:d44e4e1c13cc44d0adcaa976409e64e8	2026-04-06 12:02:15.515	t
844	850	5	eventbrite:600086072597	2026-04-05 04:40:26.549	f
583	589	4	sgculturepass:lite_delicioushunger2026	2026-04-06 08:54:46.691	t
778	784	8	esplanade:223c1ad1e0c2416faa184effd0366131	2026-04-06 12:02:15.582	t
804	810	5	eventbrite:729657363817	2026-04-05 14:17:54.716	f
825	831	5	eventbrite:1986185135206	2026-04-05 07:42:53.889	f
841	847	5	eventbrite:1986506227602	2026-04-05 04:40:26.469	f
784	790	8	esplanade:729c6678101d48368753d05d359d1390	2026-04-06 12:02:15.588	t
876	882	5	eventbrite:1982938018994	2026-04-06 08:57:29.199	f
853	859	5	eventbrite:1986628120186	2026-04-05 07:28:33.609	f
854	860	5	eventbrite:1986396934704	2026-04-05 07:28:33.612	f
858	864	5	eventbrite:1986396375030	2026-04-05 07:28:33.718	f
877	883	5	eventbrite:1984284995838	2026-04-06 08:57:29.212	f
857	863	5	eventbrite:1984610256702	2026-04-06 08:57:29.22	f
865	871	5	eventbrite:1986081143163	2026-04-05 15:03:01.285	f
867	873	5	eventbrite:1962953126643	2026-04-05 15:03:01.308	f
866	872	5	eventbrite:1970675469378	2026-04-05 15:03:01.309	f
870	876	5	eventbrite:1984753479084	2026-04-05 15:03:01.399	f
869	875	5	eventbrite:1260488247279	2026-04-05 15:03:01.402	f
868	874	5	eventbrite:1352904075509	2026-04-05 15:03:01.404	f
859	865	5	eventbrite:1985110249193	2026-04-05 08:03:09.882	f
860	866	5	eventbrite:1844999375799	2026-04-05 08:03:09.885	f
855	861	5	eventbrite:1096833270839	2026-04-05 08:03:09.967	f
861	867	5	eventbrite:887025476077	2026-04-05 08:03:09.973	f
828	834	5	eventbrite:1535605771199	2026-04-06 06:54:10.926	f
871	877	4	sgculturepass:p6shxbx88	2026-04-06 08:54:46.98	t
863	869	5	eventbrite:1985708920836	2026-04-05 09:21:53.475	f
864	870	5	eventbrite:979963496197	2026-04-05 09:21:53.582	f
856	862	5	eventbrite:1985788148809	2026-04-05 12:14:56.986	f
900	907	5	eventbrite:fallback:12	2026-04-06 12:02:02.954	t
901	908	5	eventbrite:fallback:13	2026-04-06 12:02:02.955	t
902	909	5	eventbrite:fallback:14	2026-04-06 12:02:02.956	t
903	910	5	eventbrite:fallback:15	2026-04-06 12:02:02.957	t
904	911	5	eventbrite:fallback:16	2026-04-06 12:02:02.959	t
905	912	5	eventbrite:fallback:17	2026-04-06 12:02:02.96	t
906	913	5	eventbrite:fallback:18	2026-04-06 12:02:02.962	t
907	914	5	eventbrite:fallback:19	2026-04-06 12:02:02.963	t
908	915	5	eventbrite:fallback:20	2026-04-06 12:02:02.964	t
910	917	5	eventbrite:fallback:21	2026-04-06 12:02:02.968	t
878	884	7	kallang:ocbc-great-eastern-pickleball-series-the-kallang	2026-04-06 12:02:06.222	t
879	885	7	kallang:avenged-sevenfold-asia-tour-2026	2026-04-06 12:02:06.241	t
862	868	5	eventbrite:1985896362479	2026-04-06 08:57:29.129	f
872	878	5	eventbrite:787580734177	2026-04-06 08:57:29.144	f
873	879	5	eventbrite:1979452466613	2026-04-06 08:57:29.159	f
874	880	5	eventbrite:1973011660990	2026-04-06 08:57:29.16	f
875	881	5	eventbrite:1980462583901	2026-04-06 08:57:29.168	f
887	894	5	eventbrite:1986756350727	2026-04-06 08:57:29.177	f
886	892	8	esplanade:5dc1ba7890af4facb1cf54967545a667	2026-04-06 08:57:33.468	f
888	895	5	eventbrite:fallback:0	2026-04-06 12:02:02.93	t
889	896	5	eventbrite:fallback:1	2026-04-06 12:02:02.933	t
890	897	5	eventbrite:fallback:2	2026-04-06 12:02:02.935	t
891	898	5	eventbrite:fallback:3	2026-04-06 12:02:02.937	t
892	899	5	eventbrite:fallback:4	2026-04-06 12:02:02.941	t
893	900	5	eventbrite:fallback:5	2026-04-06 12:02:02.943	t
894	901	5	eventbrite:fallback:6	2026-04-06 12:02:02.945	t
895	902	5	eventbrite:fallback:7	2026-04-06 12:02:02.947	t
896	903	5	eventbrite:fallback:8	2026-04-06 12:02:02.948	t
897	904	5	eventbrite:fallback:9	2026-04-06 12:02:02.949	t
898	905	5	eventbrite:fallback:10	2026-04-06 12:02:02.951	t
899	906	5	eventbrite:fallback:11	2026-04-06 12:02:02.952	t
880	886	7	kallang:pgl-major-singapore-2026	2026-04-06 12:02:06.246	t
909	916	8	esplanade:ac101b5f539d4c578b0e87c0c04cfc40	2026-04-06 12:02:15.604	t
881	887	8	esplanade:6525af3f71ac41ee9730517e35fface0	2026-04-06 12:02:15.606	t
882	888	8	esplanade:f3de4fcd96a04929a93f681db075b013	2026-04-06 12:02:15.607	t
883	889	8	esplanade:321c0d354ca14ee5894da0476714a2c8	2026-04-06 12:02:15.608	t
884	890	8	esplanade:07cddd14365641529461f763e2557692	2026-04-06 12:02:15.609	t
885	891	8	esplanade:61b4fc82df3747ae8f94310f5756ac81	2026-04-06 12:02:15.61	t
\.


--
-- Data for Name: analytics_snapshots; Type: TABLE DATA; Schema: public; Owner: gojio
--

COPY public.analytics_snapshots (snapshot_id, activity_id, period_start, period_end, view_count, interest_count, connection_count, generated_at) FROM stdin;
2	6	2026-03-27 16:00:00	2026-03-28 16:00:00	1	0	0	2026-03-28 03:18:13.974
46	862	2026-04-04 16:00:00	2026-04-05 16:00:00	1	0	0	2026-04-05 12:30:46.783
1	6	2026-03-27 16:00:00	2026-03-28 16:00:00	3	0	0	2026-03-28 03:18:13.966
3	306	2026-03-31 16:00:00	2026-04-01 16:00:00	1	0	0	2026-04-01 01:50:16.201
4	306	2026-03-31 16:00:00	2026-04-01 16:00:00	1	0	0	2026-04-01 01:50:16.205
5	523	2026-04-02 16:00:00	2026-04-03 16:00:00	2	0	0	2026-04-03 03:07:51.689
6	585	2026-04-03 16:00:00	2026-04-04 16:00:00	1	0	0	2026-04-04 03:08:04.833
7	585	2026-04-03 16:00:00	2026-04-04 16:00:00	1	0	0	2026-04-04 03:08:04.839
8	282	2026-04-03 16:00:00	2026-04-04 16:00:00	2	0	0	2026-04-04 03:09:09.16
9	282	2026-04-03 16:00:00	2026-04-04 16:00:00	2	0	0	2026-04-04 03:09:09.166
10	598	2026-04-03 16:00:00	2026-04-04 16:00:00	1	0	0	2026-04-04 07:12:55.967
11	598	2026-04-03 16:00:00	2026-04-04 16:00:00	1	0	0	2026-04-04 07:12:55.976
47	862	2026-04-04 16:00:00	2026-04-05 16:00:00	1	0	0	2026-04-05 12:30:46.789
48	72	2026-04-04 16:00:00	2026-04-05 16:00:00	1	0	0	2026-04-05 13:49:56.204
49	72	2026-04-04 16:00:00	2026-04-05 16:00:00	1	0	0	2026-04-05 13:49:56.213
12	597	2026-04-03 16:00:00	2026-04-04 16:00:00	5	0	0	2026-04-04 07:13:11.851
13	679	2026-04-03 16:00:00	2026-04-04 16:00:00	1	0	0	2026-04-04 07:13:47.925
14	679	2026-04-03 16:00:00	2026-04-04 16:00:00	1	0	0	2026-04-04 07:13:47.93
15	683	2026-04-03 16:00:00	2026-04-04 16:00:00	2	0	0	2026-04-04 07:14:00.763
16	677	2026-04-03 16:00:00	2026-04-04 16:00:00	2	0	0	2026-04-04 07:14:45.08
17	654	2026-04-03 16:00:00	2026-04-04 16:00:00	2	0	0	2026-04-04 07:15:40.145
18	668	2026-04-03 16:00:00	2026-04-04 16:00:00	1	0	0	2026-04-04 14:42:23.684
19	668	2026-04-03 16:00:00	2026-04-04 16:00:00	1	0	0	2026-04-04 14:42:23.691
20	826	2026-04-04 16:00:00	2026-04-05 16:00:00	1	0	0	2026-04-05 02:29:07.654
21	826	2026-04-04 16:00:00	2026-04-05 16:00:00	1	0	0	2026-04-05 02:29:07.666
24	671	2026-04-04 16:00:00	2026-04-05 16:00:00	2	0	0	2026-04-05 02:40:10.631
50	836	2026-04-04 16:00:00	2026-04-05 16:00:00	2	0	0	2026-04-05 13:50:41.87
26	658	2026-04-04 16:00:00	2026-04-05 16:00:00	1	0	0	2026-04-05 02:56:40.556
27	658	2026-04-04 16:00:00	2026-04-05 16:00:00	1	0	0	2026-04-05 02:56:40.566
28	665	2026-04-04 16:00:00	2026-04-05 16:00:00	1	0	0	2026-04-05 03:13:27.178
29	665	2026-04-04 16:00:00	2026-04-05 16:00:00	1	0	0	2026-04-05 03:13:27.181
34	863	2026-04-04 16:00:00	2026-04-05 16:00:00	6	0	0	2026-04-05 07:36:55.069
25	654	2026-04-04 16:00:00	2026-04-05 16:00:00	42	0	0	2026-04-05 02:41:44.424
51	30	2026-04-05 16:00:00	2026-04-06 16:00:00	1	0	0	2026-04-05 17:54:35.675
52	30	2026-04-05 16:00:00	2026-04-06 16:00:00	1	0	0	2026-04-05 17:54:35.68
53	99	2026-04-05 16:00:00	2026-04-06 16:00:00	2	0	0	2026-04-05 17:56:28.309
55	876	2026-04-05 16:00:00	2026-04-06 16:00:00	1	0	0	2026-04-05 18:19:20.588
54	876	2026-04-05 16:00:00	2026-04-06 16:00:00	1	0	0	2026-04-05 18:19:20.582
30	810	2026-04-04 16:00:00	2026-04-05 16:00:00	2	0	0	2026-04-05 07:18:04.559
31	810	2026-04-04 16:00:00	2026-04-05 16:00:00	2	0	0	2026-04-05 07:18:04.562
32	865	2026-04-04 16:00:00	2026-04-05 16:00:00	1	0	0	2026-04-05 07:36:26.529
33	865	2026-04-04 16:00:00	2026-04-05 16:00:00	1	0	0	2026-04-05 07:36:26.539
36	610	2026-04-04 16:00:00	2026-04-05 16:00:00	1	0	0	2026-04-05 07:53:50.839
37	610	2026-04-04 16:00:00	2026-04-05 16:00:00	1	0	0	2026-04-05 07:53:50.843
35	834	2026-04-04 16:00:00	2026-04-05 16:00:00	4	0	0	2026-04-05 07:52:59.17
38	604	2026-04-04 16:00:00	2026-04-05 16:00:00	1	0	0	2026-04-05 08:09:07.911
39	604	2026-04-04 16:00:00	2026-04-05 16:00:00	1	0	0	2026-04-05 08:09:07.915
40	600	2026-04-04 16:00:00	2026-04-05 16:00:00	3	0	0	2026-04-05 08:10:35.609
41	592	2026-04-04 16:00:00	2026-04-05 16:00:00	1	0	0	2026-04-05 09:40:40.448
42	592	2026-04-04 16:00:00	2026-04-05 16:00:00	1	0	0	2026-04-05 09:40:40.455
43	38	2026-04-04 16:00:00	2026-04-05 16:00:00	4	0	0	2026-04-05 09:41:39.317
44	254	2026-04-04 16:00:00	2026-04-05 16:00:00	1	0	0	2026-04-05 12:12:15.766
45	254	2026-04-04 16:00:00	2026-04-05 16:00:00	1	0	0	2026-04-05 12:12:15.774
57	654	2026-04-05 16:00:00	2026-04-06 16:00:00	44	0	0	2026-04-05 18:22:19.702
56	654	2026-04-05 16:00:00	2026-04-06 16:00:00	12	0	0	2026-04-05 18:22:19.693
58	893	2026-04-05 16:00:00	2026-04-06 16:00:00	6	0	0	2026-04-06 07:25:17.487
\.


--
-- Data for Name: connection_members; Type: TABLE DATA; Schema: public; Owner: gojio
--

COPY public.connection_members (connection_member_id, connection_id, participant_id, joined_at, left_at, is_active) FROM stdin;
1	1	6	2026-04-05 14:13:56.012	\N	t
2	1	5	2026-04-05 14:13:56.024	\N	t
4	2	7	2026-04-05 18:31:08.323	\N	t
5	2	5	2026-04-05 18:31:08.323	\N	t
3	1	7	2026-04-05 18:22:25.177	\N	t
6	1	8	2026-04-06 07:20:54.416	\N	t
7	3	8	2026-04-06 07:23:12.113	\N	t
8	3	5	2026-04-06 07:23:12.113	\N	t
\.


--
-- Data for Name: connection_requests; Type: TABLE DATA; Schema: public; Owner: gojio
--

COPY public.connection_requests (request_id, sender_id, receiver_id, activity_id, personal_message, status, created_at, responded_at, expires_at) FROM stdin;
1	7	5	654	Hey! I'm interested in "Eric Chou《Odyssey · Stars》 - Singapore". Want to join together?	ACCEPTED	2026-04-05 18:22:59.108	2026-04-05 18:31:08.318	2026-04-12 18:22:59.103
3	8	7	654	Hey! I'm interested in "Eric Chou《Odyssey · Stars》 - Singapore". Want to join together?	PENDING	2026-04-06 07:22:20.312	\N	2026-04-13 07:22:20.311
2	8	5	654	Hey! I'm interested in "Eric Chou《Odyssey · Stars》 - Singapore". Want to join together?	ACCEPTED	2026-04-06 07:22:19.244	2026-04-06 07:23:12.108	2026-04-13 07:22:19.238
\.


--
-- Data for Name: connections; Type: TABLE DATA; Schema: public; Owner: gojio
--

COPY public.connections (connection_id, activity_id, created_from_request_id, connection_type, status, created_at) FROM stdin;
1	654	\N	GROUP	ACTIVE	2026-04-05 14:13:56.012
2	654	1	PRIVATE	ACTIVE	2026-04-05 18:31:08.323
3	654	2	PRIVATE	ACTIVE	2026-04-06 07:23:12.113
\.


--
-- Data for Name: data_sources; Type: TABLE DATA; Schema: public; Owner: gojio
--

COPY public.data_sources (data_source_id, type, name, provider, base_url, last_sync_at, is_active) FROM stdin;
2	GOVERNMENT_API	National Monuments	National Heritage Board	https://data.gov.sg/api/action/datastore_search	\N	t
3	GOVERNMENT_API	Parks	National Parks Board	https://data.gov.sg/api/action/datastore_search	\N	t
4	GOVERNMENT_API	SG Culture Pass	National Arts Council	https://www.sgculturepass.gov.sg	2026-04-06 08:54:46.982	t
5	GOVERNMENT_API	Eventbrite Singapore Events	Eventbrite	https://www.eventbrite.sg	2026-04-06 12:02:02.969	t
7	GOVERNMENT_API	The Kallang Events	The Kallang	https://www.thekallang.com.sg	2026-04-06 12:02:06.247	t
8	GOVERNMENT_API	Esplanade Events	Esplanade	https://www.esplanade.com	2026-04-06 12:02:15.611	t
\.


--
-- Data for Name: interests; Type: TABLE DATA; Schema: public; Owner: gojio
--

COPY public.interests (interest_id, participant_id, activity_id, is_active, created_at) FROM stdin;
1	2	1	t	2026-03-28 02:50:24.059
2	3	1	t	2026-03-28 02:50:24.061
3	2	2	t	2026-03-28 02:50:24.063
4	4	3	t	2026-03-28 02:50:24.064
5	5	654	t	2026-04-05 14:13:55.98
6	7	654	t	2026-04-05 18:22:25.168
7	8	654	t	2026-04-06 07:20:54.396
\.


--
-- Data for Name: message_receipts; Type: TABLE DATA; Schema: public; Owner: gojio
--

COPY public.message_receipts (receipt_id, message_id, recipient_id, delivered_at, read_at) FROM stdin;
1	1	6	\N	\N
2	2	6	\N	\N
3	3	6	\N	\N
4	4	6	\N	\N
5	5	6	\N	\N
6	6	6	\N	\N
8	7	6	\N	\N
7	6	5	\N	2026-04-05 18:23:56.212
9	7	5	\N	2026-04-05 18:23:56.212
10	8	6	\N	\N
12	9	7	\N	2026-04-06 07:06:43.896
11	8	7	\N	2026-04-06 07:06:46.961
13	10	6	\N	\N
15	11	6	\N	\N
17	12	6	\N	\N
19	12	7	\N	\N
20	13	6	\N	\N
22	13	7	\N	\N
23	14	6	\N	\N
25	14	7	\N	\N
26	15	8	\N	\N
14	10	5	\N	2026-04-06 07:23:33.902
16	11	5	\N	2026-04-06 07:23:33.902
18	12	5	\N	2026-04-06 07:23:33.902
21	13	5	\N	2026-04-06 07:23:33.902
24	14	5	\N	2026-04-06 07:23:33.902
\.


--
-- Data for Name: messages; Type: TABLE DATA; Schema: public; Owner: gojio
--

COPY public.messages (message_id, connection_id, sender_id, content, sent_at, delivered_at, message_type) FROM stdin;
1	1	5	joined the group	2026-04-05 14:13:56.028	2026-04-05 14:13:56.027	SYSTEM
2	1	5	left the group	2026-04-05 14:18:58.575	2026-04-05 14:18:58.574	SYSTEM
3	1	5	joined the group	2026-04-05 14:19:04.448	2026-04-05 14:19:04.447	SYSTEM
4	1	5	left the group	2026-04-05 14:21:02.4	2026-04-05 14:21:02.399	SYSTEM
5	1	5	joined the group	2026-04-05 14:21:12.336	2026-04-05 14:21:12.335	SYSTEM
6	1	7	joined the group	2026-04-05 18:22:25.181	2026-04-05 18:22:25.18	SYSTEM
7	1	7	Hi everyone? Do you all have tickets already?	2026-04-05 18:22:53.361	2026-04-05 18:22:53.361	TEXT
8	1	5	Yes I have Cat 5 seats now for 12 April's concert	2026-04-05 18:24:23.551	2026-04-05 18:24:23.55	TEXT
9	2	5	Hi Chatty!	2026-04-05 18:31:23.014	2026-04-05 18:31:23.013	TEXT
10	1	7	left the group	2026-04-06 07:06:57.259	2026-04-06 07:06:57.259	SYSTEM
11	1	7	joined the group	2026-04-06 07:07:19.947	2026-04-06 07:07:19.946	SYSTEM
12	1	8	joined the group	2026-04-06 07:20:54.421	2026-04-06 07:20:54.42	SYSTEM
13	1	8	left the group	2026-04-06 07:21:45.032	2026-04-06 07:21:45.031	SYSTEM
14	1	8	joined the group	2026-04-06 07:22:03.277	2026-04-06 07:22:03.276	SYSTEM
15	3	5	Hi!	2026-04-06 07:23:17.488	2026-04-06 07:23:17.487	TEXT
\.


--
-- Data for Name: notifications; Type: TABLE DATA; Schema: public; Owner: gojio
--

COPY public.notifications (noti_id, recipient_id, type, title, description, related_activity_id, related_connection_id, related_request_id, related_message_id, is_read, created_at) FROM stdin;
2	6	MESSAGE	New Message	You have a new message from a neighbour in Bedok	\N	1	\N	7	f	2026-04-05 18:22:53.384
1	5	INTEREST_MATCH	New Interested Neighbour!	Someone else is interested in "Eric Chou《Odyssey · Stars》 - Singapore". Connect with them!	654	\N	\N	\N	t	2026-04-05 18:22:25.192
3	5	MESSAGE	New Message	You have a new message from a neighbour in Bedok	\N	1	\N	7	t	2026-04-05 18:22:53.389
4	5	CONNECTION_REQUEST	New Connection Request	A neighbour from Bedok wants to connect for "Eric Chou《Odyssey · Stars》 - Singapore"	654	\N	1	\N	t	2026-04-05 18:22:59.124
5	6	MESSAGE	New Message	You have a new message from a neighbour in Bedok	\N	1	\N	8	f	2026-04-05 18:24:23.567
6	7	MESSAGE	New Message	You have a new message from a neighbour in Bedok	\N	1	\N	8	f	2026-04-05 18:24:23.575
7	7	REQUEST_ACCEPTED	Connection Accepted!	Your connection request for "Eric Chou《Odyssey · Stars》 - Singapore" was accepted. You can now chat!	654	2	1	\N	f	2026-04-05 18:31:08.359
8	7	MESSAGE	New Message	You have a new message from a neighbour in Bedok	\N	2	\N	9	f	2026-04-05 18:31:23.031
9	7	ACTIVITY_UPDATE	Activity Updated	"Eric Chou《Odyssey · Stars》 - Singapore" has been updated.	654	\N	\N	\N	f	2026-04-05 18:42:20.223
10	7	ACTIVITY_UPDATE	Activity Updated	"Eric Chou《Odyssey · Stars》 - Singapore" has been updated.	654	\N	\N	\N	f	2026-04-05 18:42:50.112
11	7	ACTIVITY_UPDATE	Activity Updated	"Eric Chou《Odyssey · Stars》 - Singapore" has been updated.	654	\N	\N	\N	f	2026-04-05 18:44:59.572
12	7	ACTIVITY_UPDATE	Activity Updated	"Eric Chou《Odyssey · Stars》 - Singapore" has been updated.	654	\N	\N	\N	f	2026-04-05 18:53:16.739
13	5	INTEREST_MATCH	New Interested Neighbour!	Someone else is interested in "Eric Chou《Odyssey · Stars》 - Singapore". Connect with them!	654	\N	\N	\N	f	2026-04-06 07:07:19.967
14	5	INTEREST_MATCH	New Interested Neighbour!	Someone else is interested in "Eric Chou《Odyssey · Stars》 - Singapore". Connect with them!	654	\N	\N	\N	f	2026-04-06 07:20:54.432
15	7	INTEREST_MATCH	New Interested Neighbour!	Someone else is interested in "Eric Chou《Odyssey · Stars》 - Singapore". Connect with them!	654	\N	\N	\N	f	2026-04-06 07:20:54.435
16	5	INTEREST_MATCH	New Interested Neighbour!	Someone else is interested in "Eric Chou《Odyssey · Stars》 - Singapore". Connect with them!	654	\N	\N	\N	f	2026-04-06 07:22:03.286
17	7	INTEREST_MATCH	New Interested Neighbour!	Someone else is interested in "Eric Chou《Odyssey · Stars》 - Singapore". Connect with them!	654	\N	\N	\N	f	2026-04-06 07:22:03.288
18	5	CONNECTION_REQUEST	New Connection Request	A neighbour from Bedok wants to connect for "Eric Chou《Odyssey · Stars》 - Singapore"	654	\N	2	\N	f	2026-04-06 07:22:19.257
19	7	CONNECTION_REQUEST	New Connection Request	A neighbour from Bedok wants to connect for "Eric Chou《Odyssey · Stars》 - Singapore"	654	\N	3	\N	f	2026-04-06 07:22:20.322
20	8	REQUEST_ACCEPTED	Connection Accepted!	Your connection request for "Eric Chou《Odyssey · Stars》 - Singapore" was accepted. You can now chat!	654	3	2	\N	f	2026-04-06 07:23:12.151
21	8	MESSAGE	New Message	You have a new message from a neighbour in Bedok	\N	3	\N	15	f	2026-04-06 07:23:17.498
\.


--
-- Data for Name: otp_challenges; Type: TABLE DATA; Schema: public; Owner: gojio
--

COPY public.otp_challenges (challenge_id, user_id, code_hash, expires_at, attempt_count, max_attempts, consumed_at, delivery_target, created_at, updated_at) FROM stdin;
cmn9qsxiz00011iw886m7j8zy	2	$2b$10$IhM2R4F0PmzPJ2UGPFvUguRVQrH8h6tn.uZwFyKHODpp8EN0UNPAG	2026-03-28 03:05:19.253	0	5	\N	a***e@example.com	2026-03-28 03:00:19.26	2026-03-28 03:00:19.26
cmn9qxo3r000110yuyb26r6he	2	test	2026-03-28 03:05:00.327	0	5	\N	test	2026-03-28 03:04:00.328	2026-03-28 03:04:00.328
cmn9rb0cp0001zsv72w5k7hc8	3	$2b$10$kLvsVvFlaCpP/AEZwvYmzumM252Kxyt0yQR0VEtUJq391mno90cZi	2026-03-28 03:19:22.723	0	5	2026-03-28 03:15:17.577	b*b@example.com	2026-03-28 03:14:22.729	2026-03-28 03:15:17.578
cmn9rc6oe0003zsv7b32fg4lg	3	$2b$10$o5U1fCs0kv945yabBp50nObHGxXhPPDParJCtHAjsw8iO1amtZe4.	2026-03-28 03:20:17.577	0	5	2026-03-28 03:16:21.67	b*b@example.com	2026-03-28 03:15:17.582	2026-03-28 03:16:21.671
cmn9rdk4u0001qvsq2do8zice	3	$2b$10$MFs7L3tQnuT4Wid3RQPClekXuBC/5xJtyWQCejxYzWPj7zbYu7ulu	2026-03-28 03:21:21.67	1	5	\N	b*b@example.com	2026-03-28 03:16:21.678	2026-03-28 03:16:32.764
cmn9rgbf00003qvsq44ru2it8	5	$2b$10$pP9oGadV6bQcOCYrMc1Gm.F74GNQ2bWAJj1R8QmOV.MO7gMLBLdmq	2026-03-28 03:23:30.342	0	5	2026-03-28 03:20:26.64	i**********n@gmail.com	2026-03-28 03:18:30.348	2026-03-28 03:20:26.641
cmn9rit7j000112wxcoc2mjew	5	$2b$10$U8T7ptbGfIFMg2u8mpllf.1.7lYWas38QojTBY2YbkInLWJlgAmpG	2026-03-28 03:25:26.713	0	5	2026-03-28 03:20:36.155	i**********n@gmail.com	2026-03-28 03:20:26.719	2026-03-28 03:20:36.156
cmnfcyq4800019dny8fs2sy9x	5	$2b$10$ybzGVqCJJ96q1VFFEfkplO7LcFruSWB9/4B4UNc7eEwi2nbP7xT2O	2026-04-01 01:24:32.013	0	5	2026-04-01 01:20:51.898	i**********n@gmail.com	2026-04-01 01:19:32.025	2026-04-01 01:20:51.899
cmnfe0mdb0001v3og27u2tn6k	5	$2b$10$Tn5awFl32ArNCmw4UYMI8.g5w6U1y8eYVduvja/zm4nbdWZEDRlA6	2026-04-01 01:54:00.087	0	5	2026-04-01 01:50:04.713	i**********n@gmail.com	2026-04-01 01:49:00.096	2026-04-01 01:50:04.714
cmnfetd480001exickvtepwdg	5	$2b$10$tvKfD46TBhSmM7zdSXxG0OnHK0dlzCe.kZqpWorWIyI9lQCRVMLjS	2026-04-01 02:16:21.122	0	5	2026-04-01 02:12:20.361	i**********n@gmail.com	2026-04-01 02:11:21.129	2026-04-01 02:12:20.362
cmnfhb4q3000113utw3p515cv	5	$2b$10$.dnms/Hd8biKgDy.GLUTleMSE3iUpjp7DWX2/zYo7rcNiwxYMwM42	2026-04-01 03:26:09.276	0	5	2026-04-01 03:21:32.991	i**********n@gmail.com	2026-04-01 03:21:09.291	2026-04-01 03:21:32.992
cmnibogul0001wo1cz214qnor	5	$2b$10$HcptYi86q6lL.Tldqqnj4e2wR49F22HlbpRPMdMHBUsCmtCap98H.	2026-04-03 03:11:52.351	0	5	2026-04-03 03:07:19.364	i**********n@gmail.com	2026-04-03 03:06:52.365	2026-04-03 03:07:19.365
cmnjr3o0v0001hkbb4alk7t3u	5	$2b$10$koTADj.3bT3kxsY2im9pVuPhOUgHO10Ce6a26bw9nAE1vNhem2ray	2026-04-04 03:11:21.91	0	5	2026-04-04 03:06:31.823	i**********n@gmail.com	2026-04-04 03:06:21.919	2026-04-04 03:06:31.823
cmnjzvut900011jevcuerjyuz	5	$2b$10$K6O2chdKQmFcVcJvMjDUjO/cJ4Jx9hDtExoUdfCDX0IAG.H3u0qjW	2026-04-04 07:17:14.001	0	5	2026-04-04 07:12:26.622	i**********n@gmail.com	2026-04-04 07:12:14.013	2026-04-04 07:12:26.623
cmnkfxwv40001bvqw43dursgd	5	$2b$10$EqW6Gx8lxO/cNrY5COVUvelE0a//VCfLOzBVPjNoaUBc0Z5n3TGle	2026-04-04 14:46:43.829	0	5	2026-04-04 14:42:01.835	i**********n@gmail.com	2026-04-04 14:41:43.84	2026-04-04 14:42:01.836
cmnl6guvn00016n0aw1v3yj2a	5	$2b$10$l40wkcSL.h5UUeoNMqzB4u3oY2uHubQzWSFRIoAuWi5RPGz.q72P2	2026-04-05 03:09:17.744	0	5	2026-04-05 03:04:29.027	i**********n@gmail.com	2026-04-05 03:04:17.747	2026-04-05 03:04:29.027
cmnl1y0ay0001ztau9bq4al0c	5	$2b$10$e3COzdNAjyHgG.qDY2dwKOtjH7DmrxCvITxi6PCzcXaDNmr3X9cyK	2026-04-05 01:02:39.838	1	5	2026-04-05 00:59:29.09	i**********n@gmail.com	2026-04-05 00:57:39.85	2026-04-05 00:59:29.091
cmnl20clk0003ztautu4e48n0	5	$2b$10$vdOZwuIl4DCernKvUvOoUOC8gXh9dGw/eNqboA9x2HE8kTVu7dVha	2026-04-05 01:04:29.09	0	5	2026-04-05 01:00:13.276	i**********n@gmail.com	2026-04-05 00:59:29.096	2026-04-05 01:00:13.276
cmnl3awg90005ztaur69h2yip	5	$2b$10$taLZWR/iAQDgL0Kj6a0aC.UC47tfEAoPP5otN0IybKFmBzpbv6Sq2	2026-04-05 01:40:40.99	0	5	2026-04-05 01:35:55.55	i**********n@gmail.com	2026-04-05 01:35:41.002	2026-04-05 01:35:55.551
cmnl57zej0001oisd17fw9sci	5	$2b$10$/kIVofRcmtX/k9EXPZcLm.45BA3YHeo7LvKA2DaXbTBvnW0lwLezG	2026-04-05 02:34:24.083	0	5	2026-04-05 02:29:34.861	i**********n@gmail.com	2026-04-05 02:29:24.091	2026-04-05 02:29:34.862
cmnl5tnhs0001ptuaoz8wsrc6	1	$2b$10$u1EprZ8yApHu7aZhFilVTuFWqNZlN12qHxFFCiEyh9NNEg0NKX7IG	2026-04-05 02:51:15.072	0	5	2026-04-05 02:46:23.018	o*******r@gojio.sg	2026-04-05 02:46:15.088	2026-04-05 02:46:23.019
cmnl5ttme0003ptuarrkcngzl	1	$2b$10$5c7tSjFH5vpPWAXA4O3t6OklOJ8B8bh1M26EPJLBsp.Ms.LhVQUoC	2026-04-05 02:51:23.018	0	5	\N	o*******r@gojio.sg	2026-04-05 02:46:23.03	2026-04-05 02:46:23.03
cmnl7vy8o0001iltfw97ewuds	5	$2b$10$NL89u5wEpH7M5DVCI/VqAu1d7m2Ga3YI5/3meLwZBNJM28nYF.yK2	2026-04-05 03:49:01.553	0	5	2026-04-05 03:44:13.211	i**********n@gmail.com	2026-04-05 03:44:01.56	2026-04-05 03:44:13.212
cmnl9dhzd0001i09ffelpmich	5	$2b$10$xBFzJhEHjNyhqfxk28kZl.sYVfsxKyWvIFGQDpRt/FbBIoplsDbNi	2026-04-05 04:30:39.901	0	5	2026-04-05 04:25:53.982	i**********n@gmail.com	2026-04-05 04:25:39.913	2026-04-05 04:25:53.982
cmnleukdw0001119kby2xcbyl	5	$2b$10$h9gO9ahjnwxWmNNnLNC7AOkjkvTOaHOnY5C.WGm6YD9aaB4J5Ciza	2026-04-05 07:03:54.25	0	5	2026-04-05 06:59:06.037	i**********n@gmail.com	2026-04-05 06:58:54.26	2026-04-05 06:59:06.038
cmnlg5vmp0001pekieo720xig	5	$2b$10$CpPIIHlzc7heX9cWCStA4OtC0Ho.dFiiYFTnxaHdMo99sRhYJSH1i	2026-04-05 07:40:41.658	0	5	2026-04-05 07:35:53.06	i**********n@gmail.com	2026-04-05 07:35:41.666	2026-04-05 07:35:53.061
cmnlh9ghh00012588uqzmcsls	5	$2b$10$gl/4Qqq3Y8wdTQrMcz8pxOjVvnnz0YhkS0vT5Gt1T5uP4wgJZGC/2	2026-04-05 08:11:28.27	0	5	2026-04-05 08:06:39.83	i**********n@gmail.com	2026-04-05 08:06:28.278	2026-04-05 08:06:39.831
cmnlklhpt0001vz8wu72xge55	5	$2b$10$bcP23CAATKcSQIi/Kr1zwO.yj2AFXs.Egp0amjklaUdtiujVS8RAO	2026-04-05 09:44:48.584	0	5	2026-04-05 09:40:01.474	i**********n@gmail.com	2026-04-05 09:39:48.593	2026-04-05 09:40:01.475
cmnlpzn5400018ec6new7j95i	5	$2b$10$LginCUW8YnAdwiqZoWVNB.hAckLJr6uo/bH4cY7wzhx1xRTCFlOoq	2026-04-05 12:15:46.878	0	5	2026-04-05 12:10:59.518	i**********n@gmail.com	2026-04-05 12:10:46.888	2026-04-05 12:10:59.519
cmnlsbx9y0001108h38orrd85	5	$2b$10$Oyb4fRN/g.zRQScz3wcX/ed6kVZXJe6RcEz//2OnuB3kwcVqmcXm2	2026-04-05 13:21:19.113	0	5	2026-04-05 13:16:29.014	i**********n@gmail.com	2026-04-05 13:16:19.127	2026-04-05 13:16:29.015
cmnltic6p0001i0uxp62a53o8	5	$2b$10$WFo4fkXXt2/Mv.dkwTmki.r/w0a8l814N4usRdV9XRWiyBeoOfKgO	2026-04-05 13:54:17.988	0	5	2026-04-05 13:49:28.082	i**********n@gmail.com	2026-04-05 13:49:18.001	2026-04-05 13:49:28.083
cmnlummnw000110o5h9ghsj6e	5	$2b$10$VQDXP41LXj7PD5b0R7PnhORjnqjekrfefxm6e.7g9AyLhNiI0oooK	2026-04-05 14:25:37.81	0	5	2026-04-05 14:20:48.479	i**********n@gmail.com	2026-04-05 14:20:37.821	2026-04-05 14:20:48.48
cmnlviwld0001z9xpix0v3yxi	1	$2b$10$XvGwxdoqDp4M0S6rNN2CfuD0ut94CyFuSldtjwIZe6Xkn4HKqDs7O	2026-04-05 14:50:43.674	0	5	\N	o*******r@gojio.sg	2026-04-05 14:45:43.682	2026-04-05 14:45:43.682
cmnlvmgfe0003z9xp519n97si	5	$2b$10$fCIRoYFtu.6Swmb7e8aVZOYxQ4a6UNlqfCphR2wZkPzULfG7xgbe.	2026-04-05 14:53:29.35	0	5	2026-04-05 14:48:39.16	i**********n@gmail.com	2026-04-05 14:48:29.354	2026-04-05 14:48:39.16
cmnlvuba60005z9xpd6mwpuzu	5	$2b$10$p1E/0drImy1m2kUhyDCZ8uKLXDAynFV9KstDbJjASkI7Z03CXi6SO	2026-04-05 14:59:35.926	0	5	2026-04-05 14:54:51.119	i**********n@gmail.com	2026-04-05 14:54:35.935	2026-04-05 14:54:51.119
cmnlx8nvi0007z9xpdj3jb057	5	$2b$10$7npjyhN3dtmV6FZevfJFfuaxCYDDIVJxlVE95Hoc6/wlHuCyUXrkC	2026-04-05 15:38:45.042	0	5	2026-04-05 15:33:55.813	i**********n@gmail.com	2026-04-05 15:33:45.054	2026-04-05 15:33:55.814
cmnm28pes0009z9xpcap9g2xs	5	$2b$10$X0EYUuwVMvVCwTKd4hIcouT9gG3gNPt7t2NzYlvHTWKRpsDH9G4Di	2026-04-05 17:58:45.102	0	5	2026-04-05 17:53:56.927	i**********n@gmail.com	2026-04-05 17:53:45.124	2026-04-05 17:53:56.927
cmnm37rsj0001kebkc5jt05tr	5	$2b$10$L6LYqfT0FZrHxC11JOTuUugmum8Oks/MO8fhYk/cNe8jdVpQBZ1li	2026-04-05 18:26:01.161	0	5	2026-04-05 18:21:19.499	i**********n@gmail.com	2026-04-05 18:21:01.169	2026-04-05 18:21:19.499
cmnm390ex0003kebk20v7qtqz	7	$2b$10$7XX41NkiN4N7zxzqUU0pLOBDu0Pg9Q7j16pOySO9159y1xq/OLlra	2026-04-05 18:26:58.993	0	5	2026-04-05 18:22:08.562	c**********e@gmail.com	2026-04-05 18:21:59.001	2026-04-05 18:22:08.563
cmnm3axca0005kebkq3jvvdke	5	$2b$10$LupbJGqO2zsYyUGDbU8qne9pQ2aiscIOAiEeYv51eR19PEvm0C/ba	2026-04-05 18:28:28.323	0	5	2026-04-05 18:23:41.59	i**********n@gmail.com	2026-04-05 18:23:28.33	2026-04-05 18:23:41.591
cmnm4qs4d000111tc8b86l516	5	$2b$10$seL5Ur58mhQtgU44MPtNUe94hwisJn0EC2m2qeCwcfTAXP6AUUhhq	2026-04-05 19:08:47.667	0	5	2026-04-05 19:03:57.974	i**********n@gmail.com	2026-04-05 19:03:47.677	2026-04-05 19:03:57.974
cmnmujyvi00013d2lj4b1p59o	7	$2b$10$.FUI1H/u6ccZBYd5qNJJ/uco6d3DtOnULUQh6ZB9AEycIXcwpk4H6	2026-04-06 07:11:19.838	0	5	2026-04-06 07:06:41.715	c**********e@gmail.com	2026-04-06 07:06:19.855	2026-04-06 07:06:41.716
cmnmuydiu00033d2lshce2k4x	8	$2b$10$Y0Be8DhTJt0YLrEQmziMNOIBEyVP3N5gj5A./TznF6Qt0B/uKLfUq	2026-04-06 07:22:32.015	0	5	2026-04-06 07:17:44.283	i********u@gmail.com	2026-04-06 07:17:32.022	2026-04-06 07:17:44.284
cmnmv53ez00053d2ljnfrrje2	5	$2b$10$HiF77vTVB/VSK9BepHa2vOOid1JpAj/s/MGjy4OeBpEDIlklpBYYG	2026-04-06 07:27:45.504	0	5	2026-04-06 07:22:58.083	i**********n@gmail.com	2026-04-06 07:22:45.515	2026-04-06 07:22:58.084
\.


--
-- Data for Name: spatial_ref_sys; Type: TABLE DATA; Schema: public; Owner: gojio
--

COPY public.spatial_ref_sys (srid, auth_name, auth_srid, srtext, proj4text) FROM stdin;
\.


--
-- Data for Name: sync_logs; Type: TABLE DATA; Schema: public; Owner: gojio
--

COPY public.sync_logs (sync_log_id, data_source_id, started_at, ended_at, status, records_added, records_updated, error_summary) FROM stdin;
485	4	2026-04-05 18:14:41.896	\N	STARTED	0	0	\N
491	4	2026-04-05 18:48:19.491	\N	STARTED	0	0	\N
2	2	2026-03-28 02:50:41.686	2026-03-28 02:50:41.75	FAILED	0	0	API returned 422: Unprocessable Entity
3	3	2026-03-28 02:50:41.756	2026-03-28 02:50:41.988	FAILED	0	0	API returned 422: Unprocessable Entity
4	4	2026-03-28 02:50:41.996	2026-03-28 02:50:42.209	FAILED	0	0	SG Culture Pass API returned 403. Public endpoint may be bot-protected; sync skipped safely.
501	4	2026-04-06 07:41:46.349	\N	STARTED	0	0	\N
6	2	2026-03-28 02:57:38.253	2026-03-28 02:57:38.302	FAILED	0	0	API returned 422: Unprocessable Entity
7	3	2026-03-28 02:57:38.306	2026-03-28 02:57:38.357	FAILED	0	0	API returned 422: Unprocessable Entity
8	4	2026-03-28 02:57:38.362	2026-03-28 02:57:38.436	FAILED	0	0	SG Culture Pass API returned 403. Public endpoint may be bot-protected; sync skipped safely.
10	2	2026-03-28 03:05:50.207	2026-03-28 03:05:50.403	FAILED	0	0	API returned 422: Unprocessable Entity
11	3	2026-03-28 03:05:50.41	2026-03-28 03:05:50.469	FAILED	0	0	API returned 422: Unprocessable Entity
12	4	2026-03-28 03:05:50.476	2026-03-28 03:05:51.177	FAILED	0	0	SG Culture Pass API returned 403. Public endpoint may be bot-protected; sync skipped safely.
14	2	2026-03-28 03:13:42.009	2026-03-28 03:13:42.063	FAILED	0	0	API returned 422: Unprocessable Entity
15	3	2026-03-28 03:13:42.068	2026-03-28 03:13:42.12	FAILED	0	0	API returned 422: Unprocessable Entity
16	4	2026-03-28 03:13:42.123	2026-03-28 03:13:42.205	FAILED	0	0	SG Culture Pass API returned 403. Public endpoint may be bot-protected; sync skipped safely.
18	2	2026-03-28 03:16:09.542	2026-03-28 03:16:09.619	FAILED	0	0	API returned 422: Unprocessable Entity
19	3	2026-03-28 03:16:09.624	2026-03-28 03:16:09.678	FAILED	0	0	API returned 422: Unprocessable Entity
20	4	2026-03-28 03:16:09.685	2026-03-28 03:16:09.778	FAILED	0	0	SG Culture Pass API returned 403. Public endpoint may be bot-protected; sync skipped safely.
22	2	2026-03-28 03:20:16.473	2026-03-28 03:20:16.619	FAILED	0	0	API returned 422: Unprocessable Entity
23	3	2026-03-28 03:20:16.626	2026-03-28 03:20:16.784	FAILED	0	0	API returned 422: Unprocessable Entity
24	4	2026-03-28 03:20:16.79	2026-03-28 03:20:16.866	FAILED	0	0	SG Culture Pass API returned 403. Public endpoint may be bot-protected; sync skipped safely.
27	2	2026-03-28 03:25:28.257	2026-03-28 03:25:28.305	FAILED	0	0	API returned 422: Unprocessable Entity
28	3	2026-03-28 03:25:28.31	2026-03-28 03:25:28.444	FAILED	0	0	API returned 422: Unprocessable Entity
29	4	2026-03-28 03:25:28.451	2026-03-28 03:25:28.548	FAILED	0	0	SG Culture Pass API returned 403. Public endpoint may be bot-protected; sync skipped safely.
31	2	2026-04-01 01:17:21.089	2026-04-01 01:17:21.14	FAILED	0	0	API returned 422: Unprocessable Entity
32	3	2026-04-01 01:17:21.144	2026-04-01 01:17:21.394	FAILED	0	0	API returned 422: Unprocessable Entity
33	4	2026-04-01 01:17:21.401	2026-04-01 01:17:21.417	FAILED	0	0	browserType.launch: Executable doesn't exist at /Users/ian/Library/Caches/ms-playwright/chromium_headless_shell-1217/chrome-headless-shell-mac-arm64/chrome-headless-shell\n╔════════════════════════════════════════════════════════════╗\n║ Looks like Playwright was just installed or updated.       ║\n║ Please run the following command to download new browsers: ║\n║                                                            ║\n║     npx playwright install                                 ║\n║                                                            ║\n║ <3 Playwright Team                                         ║\n╚════════════════════════════════════════════════════════════╝
35	2	2026-04-01 01:18:52.107	2026-04-01 01:18:52.205	FAILED	0	0	API returned 422: Unprocessable Entity
36	3	2026-04-01 01:18:52.21	2026-04-01 01:18:52.313	FAILED	0	0	API returned 422: Unprocessable Entity
37	4	2026-04-01 01:18:52.319	2026-04-01 01:18:56.713	SUCCESS	300	0	\N
39	2	2026-04-01 01:48:45.77	2026-04-01 01:48:45.989	FAILED	0	0	API returned 422: Unprocessable Entity
40	3	2026-04-01 01:48:45.997	2026-04-01 01:48:46.07	FAILED	0	0	API returned 422: Unprocessable Entity
41	4	2026-04-01 01:48:46.077	2026-04-01 01:48:49.215	SUCCESS	0	300	\N
43	2	2026-04-01 02:10:53.883	2026-04-01 02:10:53.948	FAILED	0	0	API returned 422: Unprocessable Entity
44	3	2026-04-01 02:10:53.954	2026-04-01 02:10:54.004	FAILED	0	0	API returned 422: Unprocessable Entity
45	4	2026-04-01 02:10:54.011	2026-04-01 02:10:59.534	SUCCESS	0	300	\N
47	2	2026-04-01 03:20:55.061	2026-04-01 03:20:55.126	FAILED	0	0	API returned 422: Unprocessable Entity
48	3	2026-04-01 03:20:55.131	2026-04-01 03:20:55.215	FAILED	0	0	API returned 422: Unprocessable Entity
49	4	2026-04-01 03:20:55.225	2026-04-01 03:21:01.253	SUCCESS	0	300	\N
51	2	2026-04-03 03:00:17.557	2026-04-03 03:00:17.614	FAILED	0	0	API returned 422: Unprocessable Entity
52	3	2026-04-03 03:00:17.623	2026-04-03 03:00:17.687	FAILED	0	0	API returned 422: Unprocessable Entity
53	4	2026-04-03 03:00:17.695	2026-04-03 03:00:21.946	SUCCESS	217	83	\N
55	2	2026-04-03 03:03:29.584	2026-04-03 03:03:29.65	FAILED	0	0	API returned 422: Unprocessable Entity
56	3	2026-04-03 03:03:29.656	2026-04-03 03:03:29.805	FAILED	0	0	API returned 422: Unprocessable Entity
57	4	2026-04-03 03:03:29.811	2026-04-03 03:03:32.294	SUCCESS	0	300	\N
59	2	2026-04-03 03:04:35.796	2026-04-03 03:04:35.855	FAILED	0	0	API returned 422: Unprocessable Entity
60	3	2026-04-03 03:04:35.86	2026-04-03 03:04:35.912	FAILED	0	0	API returned 422: Unprocessable Entity
61	4	2026-04-03 03:04:35.918	2026-04-03 03:04:38.249	SUCCESS	0	300	\N
63	2	2026-04-03 03:06:32.17	2026-04-03 03:06:32.229	FAILED	0	0	API returned 422: Unprocessable Entity
64	3	2026-04-03 03:06:32.235	2026-04-03 03:06:32.29	FAILED	0	0	API returned 422: Unprocessable Entity
65	4	2026-04-03 03:06:32.3	2026-04-03 03:06:34.337	SUCCESS	0	300	\N
486	4	2026-04-05 18:32:59.303	\N	STARTED	0	0	\N
67	2	2026-04-03 03:14:11.381	2026-04-03 03:14:11.448	FAILED	0	0	API returned 422: Unprocessable Entity
68	3	2026-04-03 03:14:11.456	2026-04-03 03:14:11.53	FAILED	0	0	API returned 422: Unprocessable Entity
69	4	2026-04-03 03:14:11.541	2026-04-03 03:14:13.651	SUCCESS	0	300	\N
492	4	2026-04-06 06:31:31.998	2026-04-06 06:51:26.082	SUCCESS	1	299	\N
502	4	2026-04-06 07:42:00.366	\N	STARTED	0	0	\N
71	2	2026-04-03 03:16:36.641	2026-04-03 03:16:36.773	FAILED	0	0	API returned 422: Unprocessable Entity
72	3	2026-04-03 03:16:36.779	2026-04-03 03:16:36.846	FAILED	0	0	API returned 422: Unprocessable Entity
73	4	2026-04-03 03:16:36.852	2026-04-03 03:16:38.934	SUCCESS	0	300	\N
509	4	2026-04-06 09:34:53.966	2026-04-06 09:34:53.994	FAILED	0	0	browserType.launch: Executable doesn't exist at /ms-playwright/chromium_headless_shell-1217/chrome-linux/headless_shell\n╔════════════════════════════════════════════════════════╗\n║ Looks like Playwright was just updated to 1.59.1.      ║\n║ Please update docker image as well.                    ║\n║ -  current: mcr.microsoft.com/playwright:v1.54.2-jammy ║\n║ - required: mcr.microsoft.com/playwright:v1.59.1-jammy ║\n║                                                        ║\n║ <3 Playwright Team                                     ║\n╚════════════════════════════════════════════════════════╝
75	2	2026-04-04 03:02:07.056	2026-04-04 03:02:07.189	FAILED	0	0	API returned 422: Unprocessable Entity
76	3	2026-04-04 03:02:07.197	2026-04-04 03:02:07.31	FAILED	0	0	API returned 422: Unprocessable Entity
77	4	2026-04-04 03:02:07.318	2026-04-04 03:04:13.403	SUCCESS	2	298	\N
78	5	2026-04-04 03:04:13.407	2026-04-04 03:07:25.552	SUCCESS	62	0	\N
510	5	2026-04-06 09:34:53.999	2026-04-06 09:34:55.781	SUCCESS	21	0	\N
80	2	2026-04-04 07:10:19.351	2026-04-04 07:10:19.421	FAILED	0	0	API returned 422: Unprocessable Entity
81	3	2026-04-04 07:10:19.427	2026-04-04 07:10:19.494	FAILED	0	0	API returned 422: Unprocessable Entity
82	4	2026-04-04 07:10:19.502	2026-04-04 07:10:33.089	SUCCESS	17	283	\N
83	5	2026-04-04 07:10:33.092	2026-04-04 07:13:18.809	SUCCESS	12	54	\N
511	7	2026-04-06 09:34:55.782	2026-04-06 09:34:58.099	SUCCESS	0	22	\N
85	7	2026-04-04 07:13:19.274	2026-04-04 07:13:21.474	SUCCESS	22	0	\N
86	8	2026-04-04 07:13:21.477	2026-04-04 07:13:21.828	SUCCESS	11	0	\N
512	8	2026-04-06 09:34:58.101	2026-04-06 09:35:03.705	SUCCESS	1	119	\N
88	2	2026-04-04 14:39:50.56	2026-04-04 14:39:50.706	FAILED	0	0	API returned 422: Unprocessable Entity
89	3	2026-04-04 14:39:50.71	2026-04-04 14:39:50.827	FAILED	0	0	API returned 422: Unprocessable Entity
90	4	2026-04-04 14:39:50.833	2026-04-04 14:40:01.898	SUCCESS	0	300	\N
91	5	2026-04-04 14:40:01.902	2026-04-04 14:42:41.207	SUCCESS	2	64	\N
93	7	2026-04-04 14:42:42.315	2026-04-04 14:42:44.701	SUCCESS	0	22	\N
94	8	2026-04-04 14:42:44.705	2026-04-04 14:42:47.218	SUCCESS	120	0	\N
96	2	2026-04-04 18:22:51.642	2026-04-04 18:22:51.708	FAILED	0	0	API returned 422: Unprocessable Entity
97	3	2026-04-04 18:22:51.713	2026-04-04 18:22:51.883	FAILED	0	0	API returned 422: Unprocessable Entity
98	4	2026-04-04 18:22:51.888	2026-04-04 18:23:04.489	SUCCESS	0	300	\N
99	5	2026-04-04 18:23:04.493	2026-04-04 18:25:18.915	SUCCESS	6	49	\N
101	7	2026-04-04 18:25:19.186	2026-04-04 18:25:21.581	SUCCESS	0	22	\N
102	8	2026-04-04 18:25:21.585	2026-04-04 18:25:30.062	SUCCESS	3	117	\N
104	2	2026-04-05 01:37:05.744	2026-04-05 01:37:05.937	FAILED	0	0	API returned 422: Unprocessable Entity
105	3	2026-04-05 01:37:05.946	2026-04-05 01:37:06.028	FAILED	0	0	API returned 422: Unprocessable Entity
106	4	2026-04-05 01:37:06.035	2026-04-05 01:38:12.064	SUCCESS	0	300	\N
107	5	2026-04-05 01:38:12.067	\N	STARTED	0	0	\N
109	2	2026-04-05 01:38:44.722	2026-04-05 01:38:44.946	FAILED	0	0	API returned 422: Unprocessable Entity
110	3	2026-04-05 01:38:44.953	2026-04-05 01:38:45.096	FAILED	0	0	API returned 422: Unprocessable Entity
111	4	2026-04-05 01:38:45.103	\N	STARTED	0	0	\N
113	2	2026-04-05 01:39:10.757	2026-04-05 01:39:11.126	FAILED	0	0	API returned 422: Unprocessable Entity
114	3	2026-04-05 01:39:11.134	2026-04-05 01:39:11.488	FAILED	0	0	API returned 422: Unprocessable Entity
115	4	2026-04-05 01:39:11.494	2026-04-05 01:39:49.256	SUCCESS	0	300	\N
116	5	2026-04-05 01:39:49.259	2026-04-05 01:46:01.191	SUCCESS	13	49	\N
118	7	2026-04-05 01:46:02.363	2026-04-05 01:46:06.614	SUCCESS	0	22	\N
119	8	2026-04-05 01:46:06.618	2026-04-05 01:46:10.86	SUCCESS	0	120	\N
121	2	2026-04-05 02:33:15.356	2026-04-05 02:33:15.41	FAILED	0	0	API returned 422: Unprocessable Entity
122	3	2026-04-05 02:33:15.419	2026-04-05 02:33:15.478	FAILED	0	0	API returned 422: Unprocessable Entity
123	4	2026-04-05 02:33:15.483	\N	STARTED	0	0	\N
125	2	2026-04-05 02:33:23.279	2026-04-05 02:33:23.324	FAILED	0	0	API returned 422: Unprocessable Entity
126	3	2026-04-05 02:33:23.328	2026-04-05 02:33:23.377	FAILED	0	0	API returned 422: Unprocessable Entity
127	4	2026-04-05 02:33:23.382	\N	STARTED	0	0	\N
129	2	2026-04-05 02:33:30.225	2026-04-05 02:33:30.275	FAILED	0	0	API returned 422: Unprocessable Entity
130	3	2026-04-05 02:33:30.281	2026-04-05 02:33:30.336	FAILED	0	0	API returned 422: Unprocessable Entity
131	4	2026-04-05 02:33:30.344	\N	STARTED	0	0	\N
133	2	2026-04-05 02:33:38.531	2026-04-05 02:33:38.583	FAILED	0	0	API returned 422: Unprocessable Entity
134	3	2026-04-05 02:33:38.587	2026-04-05 02:33:38.649	FAILED	0	0	API returned 422: Unprocessable Entity
135	4	2026-04-05 02:33:38.657	\N	STARTED	0	0	\N
137	2	2026-04-05 02:33:46.501	2026-04-05 02:33:46.557	FAILED	0	0	API returned 422: Unprocessable Entity
138	3	2026-04-05 02:33:46.563	2026-04-05 02:33:46.62	FAILED	0	0	API returned 422: Unprocessable Entity
139	4	2026-04-05 02:33:46.625	2026-04-05 02:33:51.359	SUCCESS	0	300	\N
140	5	2026-04-05 02:33:51.367	2026-04-05 02:36:10.112	SUCCESS	6	49	\N
142	7	2026-04-05 02:36:10.342	2026-04-05 02:36:13.306	SUCCESS	0	22	\N
143	8	2026-04-05 02:36:13.311	2026-04-05 02:36:18.029	SUCCESS	0	120	\N
145	2	2026-04-05 02:42:07.081	2026-04-05 02:42:07.14	FAILED	0	0	API returned 422: Unprocessable Entity
146	3	2026-04-05 02:42:07.146	2026-04-05 02:42:07.317	FAILED	0	0	API returned 422: Unprocessable Entity
147	4	2026-04-05 02:42:07.324	2026-04-05 02:42:17.444	SUCCESS	0	300	\N
148	5	2026-04-05 02:42:17.449	\N	STARTED	0	0	\N
150	2	2026-04-05 02:42:36.622	2026-04-05 02:42:36.681	FAILED	0	0	API returned 422: Unprocessable Entity
151	3	2026-04-05 02:42:36.687	2026-04-05 02:42:36.737	FAILED	0	0	API returned 422: Unprocessable Entity
152	4	2026-04-05 02:42:36.745	2026-04-05 02:42:41.508	SUCCESS	0	300	\N
153	5	2026-04-05 02:42:41.515	\N	STARTED	0	0	\N
487	4	2026-04-05 18:37:00.328	\N	STARTED	0	0	\N
155	2	2026-04-05 02:44:22.221	2026-04-05 02:44:22.276	FAILED	0	0	API returned 422: Unprocessable Entity
156	3	2026-04-05 02:44:22.282	2026-04-05 02:44:22.367	FAILED	0	0	API returned 422: Unprocessable Entity
157	4	2026-04-05 02:44:22.372	2026-04-05 02:44:26.482	SUCCESS	0	300	\N
493	5	2026-04-06 06:51:26.085	2026-04-06 06:54:11.027	SUCCESS	6	58	\N
160	2	2026-04-05 02:46:34.281	2026-04-05 02:46:34.332	FAILED	0	0	API returned 422: Unprocessable Entity
161	3	2026-04-05 02:46:34.336	2026-04-05 02:46:34.404	FAILED	0	0	API returned 422: Unprocessable Entity
162	4	2026-04-05 02:46:34.411	2026-04-05 02:46:38.738	SUCCESS	0	300	\N
158	5	2026-04-05 02:44:26.485	2026-04-05 02:46:57.865	SUCCESS	3	59	\N
494	7	2026-04-06 06:54:11.029	2026-04-06 06:54:13.611	SUCCESS	3	19	\N
165	7	2026-04-05 02:46:58.157	2026-04-05 02:47:00.429	SUCCESS	0	22	\N
166	8	2026-04-05 02:47:00.432	2026-04-05 02:47:02.563	SUCCESS	0	120	\N
163	5	2026-04-05 02:46:38.741	2026-04-05 02:49:09.121	SUCCESS	1	62	\N
495	8	2026-04-06 06:54:13.616	2026-04-06 06:54:15.467	SUCCESS	6	114	\N
503	4	2026-04-06 07:46:31.716	\N	STARTED	0	0	\N
168	7	2026-04-05 02:49:09.41	2026-04-05 02:49:11.799	SUCCESS	0	22	\N
169	8	2026-04-05 02:49:11.804	2026-04-05 02:49:13.786	SUCCESS	0	120	\N
513	4	2026-04-06 12:02:00.964	2026-04-06 12:02:00.994	FAILED	0	0	browserType.launch: Executable doesn't exist at /ms-playwright/chromium_headless_shell-1217/chrome-linux/headless_shell\n╔════════════════════════════════════════════════════════╗\n║ Looks like Playwright was just updated to 1.59.1.      ║\n║ Please update docker image as well.                    ║\n║ -  current: mcr.microsoft.com/playwright:v1.54.2-jammy ║\n║ - required: mcr.microsoft.com/playwright:v1.59.1-jammy ║\n║                                                        ║\n║ <3 Playwright Team                                     ║\n╚════════════════════════════════════════════════════════╝
171	2	2026-04-05 02:59:26.333	2026-04-05 02:59:26.394	FAILED	0	0	API returned 422: Unprocessable Entity
172	3	2026-04-05 02:59:26.401	2026-04-05 02:59:26.461	FAILED	0	0	API returned 422: Unprocessable Entity
173	4	2026-04-05 02:59:26.469	2026-04-05 02:59:46.369	SUCCESS	0	300	\N
514	5	2026-04-06 12:02:01	2026-04-06 12:02:02.968	SUCCESS	1	21	\N
176	2	2026-04-05 02:59:52.271	2026-04-05 02:59:54.852	FAILED	0	0	API returned 422: Unprocessable Entity
177	3	2026-04-05 02:59:54.861	2026-04-05 02:59:55.168	FAILED	0	0	API returned 422: Unprocessable Entity
178	4	2026-04-05 02:59:55.175	2026-04-05 03:00:27.006	SUCCESS	0	300	\N
174	5	2026-04-05 02:59:46.374	2026-04-05 03:03:24.1	SUCCESS	5	58	\N
515	7	2026-04-06 12:02:02.97	2026-04-06 12:02:06.247	SUCCESS	0	22	\N
181	7	2026-04-05 03:03:24.354	2026-04-05 03:03:27.098	SUCCESS	0	22	\N
182	8	2026-04-05 03:03:27.103	2026-04-05 03:03:35.573	SUCCESS	0	120	\N
179	5	2026-04-05 03:00:27.009	2026-04-05 03:03:43.371	SUCCESS	0	63	\N
516	8	2026-04-06 12:02:06.249	2026-04-06 12:02:15.61	SUCCESS	0	120	\N
184	7	2026-04-05 03:03:43.555	2026-04-05 03:03:43.802	SUCCESS	0	22	\N
185	8	2026-04-05 03:03:43.805	2026-04-05 03:03:52.264	SUCCESS	0	120	\N
187	2	2026-04-05 03:09:08.42	2026-04-05 03:09:08.48	FAILED	0	0	API returned 422: Unprocessable Entity
188	3	2026-04-05 03:09:08.487	2026-04-05 03:09:08.556	FAILED	0	0	API returned 422: Unprocessable Entity
189	4	2026-04-05 03:09:08.564	2026-04-05 03:09:13.038	SUCCESS	0	300	\N
192	2	2026-04-05 03:09:16.72	2026-04-05 03:09:16.769	FAILED	0	0	API returned 422: Unprocessable Entity
193	3	2026-04-05 03:09:16.774	2026-04-05 03:09:16.82	FAILED	0	0	API returned 422: Unprocessable Entity
194	4	2026-04-05 03:09:16.825	2026-04-05 03:09:21.068	SUCCESS	0	300	\N
190	5	2026-04-05 03:09:13.043	2026-04-05 03:11:40.649	SUCCESS	0	62	\N
197	7	2026-04-05 03:11:40.93	2026-04-05 03:11:43.522	SUCCESS	0	22	\N
198	8	2026-04-05 03:11:43.526	2026-04-05 03:11:52.226	SUCCESS	0	120	\N
195	5	2026-04-05 03:09:21.071	2026-04-05 03:12:05.535	SUCCESS	2	67	\N
200	7	2026-04-05 03:12:05.691	2026-04-05 03:12:05.945	SUCCESS	0	22	\N
201	8	2026-04-05 03:12:05.948	2026-04-05 03:12:15.153	SUCCESS	0	120	\N
203	2	2026-04-05 03:23:36.007	2026-04-05 03:23:36.079	FAILED	0	0	API returned 422: Unprocessable Entity
204	3	2026-04-05 03:23:36.087	2026-04-05 03:23:36.148	FAILED	0	0	API returned 422: Unprocessable Entity
205	4	2026-04-05 03:23:36.155	2026-04-05 03:23:58.237	SUCCESS	0	300	\N
208	2	2026-04-05 03:23:59.209	2026-04-05 03:23:59.26	FAILED	0	0	API returned 422: Unprocessable Entity
209	3	2026-04-05 03:23:59.27	2026-04-05 03:23:59.332	FAILED	0	0	API returned 422: Unprocessable Entity
210	4	2026-04-05 03:23:59.335	2026-04-05 03:24:43.594	SUCCESS	0	300	\N
206	5	2026-04-05 03:23:58.24	2026-04-05 03:27:53.998	SUCCESS	0	56	\N
213	7	2026-04-05 03:27:54.536	2026-04-05 03:27:57.671	SUCCESS	0	22	\N
214	8	2026-04-05 03:27:57.674	2026-04-05 03:28:06.92	SUCCESS	0	120	\N
211	5	2026-04-05 03:24:43.596	2026-04-05 03:28:19.461	SUCCESS	0	56	\N
216	7	2026-04-05 03:28:19.71	2026-04-05 03:28:20.051	SUCCESS	0	22	\N
217	8	2026-04-05 03:28:20.055	2026-04-05 03:28:28.142	SUCCESS	0	120	\N
219	2	2026-04-05 03:33:47.228	2026-04-05 03:33:47.293	FAILED	0	0	API returned 422: Unprocessable Entity
220	3	2026-04-05 03:33:47.297	2026-04-05 03:33:47.425	FAILED	0	0	API returned 422: Unprocessable Entity
223	2	2026-04-05 03:33:56.679	2026-04-05 03:33:57.207	FAILED	0	0	API returned 422: Unprocessable Entity
224	3	2026-04-05 03:33:57.218	2026-04-05 03:33:57.742	FAILED	0	0	API returned 422: Unprocessable Entity
221	4	2026-04-05 03:33:47.43	2026-04-05 03:34:22.031	SUCCESS	0	300	\N
225	4	2026-04-05 03:33:57.749	2026-04-05 03:34:23.33	SUCCESS	0	300	\N
226	5	2026-04-05 03:34:22.037	2026-04-05 03:37:37.169	SUCCESS	0	55	\N
229	7	2026-04-05 03:37:37.529	2026-04-05 03:38:46.994	SUCCESS	0	22	\N
230	8	2026-04-05 03:38:46.999	2026-04-05 03:38:50.941	SUCCESS	0	120	\N
227	5	2026-04-05 03:34:23.333	2026-04-05 03:38:55.846	SUCCESS	1	59	\N
232	7	2026-04-05 03:38:56.124	2026-04-05 03:40:03.404	SUCCESS	0	22	\N
233	8	2026-04-05 03:40:03.407	2026-04-05 03:40:06.615	SUCCESS	0	120	\N
235	2	2026-04-05 03:53:17.849	2026-04-05 03:53:17.911	FAILED	0	0	API returned 422: Unprocessable Entity
236	3	2026-04-05 03:53:17.919	2026-04-05 03:53:18.043	FAILED	0	0	API returned 422: Unprocessable Entity
237	4	2026-04-05 03:53:18.051	\N	STARTED	0	0	\N
239	2	2026-04-05 03:53:27.41	2026-04-05 03:53:27.46	FAILED	0	0	API returned 422: Unprocessable Entity
240	3	2026-04-05 03:53:27.465	2026-04-05 03:53:27.517	FAILED	0	0	API returned 422: Unprocessable Entity
241	4	2026-04-05 03:53:27.523	2026-04-05 03:53:58.6	SUCCESS	0	300	\N
242	5	2026-04-05 03:53:58.605	2026-04-05 03:56:49.774	SUCCESS	0	59	\N
244	7	2026-04-05 03:56:50.027	2026-04-05 03:57:53.131	SUCCESS	0	22	\N
245	8	2026-04-05 03:57:53.133	2026-04-05 03:57:55.159	SUCCESS	0	120	\N
488	4	2026-04-05 18:40:24.17	\N	STARTED	0	0	\N
496	4	2026-04-06 07:33:07.828	\N	STARTED	0	0	\N
247	2	2026-04-05 04:01:37.199	2026-04-05 04:01:37.265	FAILED	0	0	API returned 422: Unprocessable Entity
248	3	2026-04-05 04:01:37.272	2026-04-05 04:01:37.328	FAILED	0	0	API returned 422: Unprocessable Entity
249	4	2026-04-05 04:01:37.334	\N	STARTED	0	0	\N
504	4	2026-04-06 08:26:18.9	\N	STARTED	0	0	\N
251	2	2026-04-05 04:01:52.985	2026-04-05 04:01:53.034	FAILED	0	0	API returned 422: Unprocessable Entity
252	3	2026-04-05 04:01:53.04	2026-04-05 04:01:53.095	FAILED	0	0	API returned 422: Unprocessable Entity
253	4	2026-04-05 04:01:53.102	2026-04-05 04:02:13.71	SUCCESS	0	300	\N
254	5	2026-04-05 04:02:13.717	\N	STARTED	0	0	\N
256	2	2026-04-05 04:02:21.914	2026-04-05 04:02:21.964	FAILED	0	0	API returned 422: Unprocessable Entity
257	3	2026-04-05 04:02:21.968	2026-04-05 04:02:22.016	FAILED	0	0	API returned 422: Unprocessable Entity
260	2	2026-04-05 04:02:29.224	2026-04-05 04:02:29.634	FAILED	0	0	API returned 422: Unprocessable Entity
261	3	2026-04-05 04:02:29.641	2026-04-05 04:02:29.704	FAILED	0	0	API returned 422: Unprocessable Entity
258	4	2026-04-05 04:02:22.023	2026-04-05 04:02:55.128	SUCCESS	0	300	\N
262	4	2026-04-05 04:02:29.708	2026-04-05 04:03:00.117	SUCCESS	0	300	\N
263	5	2026-04-05 04:02:55.139	2026-04-05 04:06:28.718	SUCCESS	0	60	\N
266	7	2026-04-05 04:06:29.392	2026-04-05 04:06:32.116	SUCCESS	0	22	\N
264	5	2026-04-05 04:03:00.121	2026-04-05 04:06:36.284	SUCCESS	5	58	\N
269	7	2026-04-05 04:06:36.532	2026-04-05 04:06:36.877	SUCCESS	0	22	\N
267	8	2026-04-05 04:06:32.122	2026-04-05 04:06:40.799	SUCCESS	0	120	\N
270	8	2026-04-05 04:06:36.88	2026-04-05 04:06:45.326	SUCCESS	0	120	\N
272	2	2026-04-05 04:19:43.74	2026-04-05 04:19:43.809	FAILED	0	0	API returned 422: Unprocessable Entity
273	3	2026-04-05 04:19:43.813	2026-04-05 04:19:44.124	FAILED	0	0	API returned 422: Unprocessable Entity
274	4	2026-04-05 04:19:44.131	2026-04-05 04:19:48.893	SUCCESS	0	300	\N
277	2	2026-04-05 04:20:59.844	2026-04-05 04:20:59.928	FAILED	0	0	API returned 422: Unprocessable Entity
278	3	2026-04-05 04:20:59.934	2026-04-05 04:21:00.026	FAILED	0	0	API returned 422: Unprocessable Entity
279	4	2026-04-05 04:21:00.033	2026-04-05 04:21:06.717	SUCCESS	0	300	\N
275	5	2026-04-05 04:19:48.899	2026-04-05 04:22:33.044	SUCCESS	1	68	\N
282	7	2026-04-05 04:22:33.437	2026-04-05 04:22:34.931	SUCCESS	0	22	\N
283	8	2026-04-05 04:22:34.935	2026-04-05 04:22:43.433	SUCCESS	0	120	\N
280	5	2026-04-05 04:21:06.719	2026-04-05 04:23:51.739	SUCCESS	2	66	\N
285	7	2026-04-05 04:23:51.906	2026-04-05 04:23:53.659	SUCCESS	0	22	\N
286	8	2026-04-05 04:23:53.663	2026-04-05 04:24:01.842	SUCCESS	0	120	\N
288	2	2026-04-05 04:36:56.845	2026-04-05 04:36:56.918	FAILED	0	0	API returned 422: Unprocessable Entity
289	3	2026-04-05 04:36:56.925	2026-04-05 04:36:56.998	FAILED	0	0	API returned 422: Unprocessable Entity
290	4	2026-04-05 04:36:57.006	2026-04-05 04:37:21.149	SUCCESS	0	300	\N
291	5	2026-04-05 04:37:21.154	2026-04-05 04:40:26.57	SUCCESS	4	56	\N
293	7	2026-04-05 04:40:26.993	2026-04-05 04:40:30.048	SUCCESS	0	22	\N
294	8	2026-04-05 04:40:30.053	2026-04-05 04:40:31.99	SUCCESS	0	120	\N
296	2	2026-04-05 07:23:27.654	2026-04-05 07:23:27.843	FAILED	0	0	API returned 422: Unprocessable Entity
297	3	2026-04-05 07:23:27.853	2026-04-05 07:23:27.968	FAILED	0	0	API returned 422: Unprocessable Entity
298	4	2026-04-05 07:23:27.976	\N	STARTED	0	0	\N
300	2	2026-04-05 07:23:39.265	2026-04-05 07:23:39.322	FAILED	0	0	API returned 422: Unprocessable Entity
301	3	2026-04-05 07:23:39.328	2026-04-05 07:23:39.391	FAILED	0	0	API returned 422: Unprocessable Entity
302	4	2026-04-05 07:23:39.4	\N	STARTED	0	0	\N
304	2	2026-04-05 07:23:45.664	2026-04-05 07:23:45.713	FAILED	0	0	API returned 422: Unprocessable Entity
305	3	2026-04-05 07:23:45.719	2026-04-05 07:23:45.765	FAILED	0	0	API returned 422: Unprocessable Entity
306	4	2026-04-05 07:23:45.772	2026-04-05 07:24:19.152	SUCCESS	0	300	\N
307	5	2026-04-05 07:24:19.157	2026-04-05 07:28:33.719	SUCCESS	7	58	\N
310	7	2026-04-05 07:28:35.055	2026-04-05 07:28:38.214	SUCCESS	0	21	\N
311	8	2026-04-05 07:28:38.218	2026-04-05 07:28:48.311	SUCCESS	0	120	\N
308	5	2026-04-05 07:26:39.447	2026-04-05 07:29:59.567	SUCCESS	3	53	\N
313	2	2026-04-05 07:39:13.356	2026-04-05 07:39:13.426	FAILED	0	0	API returned 422: Unprocessable Entity
314	3	2026-04-05 07:39:13.433	2026-04-05 07:39:13.497	FAILED	0	0	API returned 422: Unprocessable Entity
315	4	2026-04-05 07:39:13.504	\N	STARTED	0	0	\N
317	2	2026-04-05 07:39:21.522	2026-04-05 07:39:21.604	FAILED	0	0	API returned 422: Unprocessable Entity
318	3	2026-04-05 07:39:21.61	2026-04-05 07:39:21.726	FAILED	0	0	API returned 422: Unprocessable Entity
319	4	2026-04-05 07:39:21.734	2026-04-05 07:39:58.396	SUCCESS	0	300	\N
320	5	2026-04-05 07:39:22.484	2026-04-05 07:42:53.953	SUCCESS	0	61	\N
321	5	2026-04-05 07:39:58.399	2026-04-05 07:43:05.387	SUCCESS	1	61	\N
323	7	2026-04-05 07:43:05.715	2026-04-05 07:43:07.849	SUCCESS	0	21	\N
324	8	2026-04-05 07:43:07.854	2026-04-05 07:43:09.807	SUCCESS	0	120	\N
326	2	2026-04-05 07:47:37.319	2026-04-05 07:47:37.377	FAILED	0	0	API returned 422: Unprocessable Entity
327	3	2026-04-05 07:47:37.384	2026-04-05 07:47:37.438	FAILED	0	0	API returned 422: Unprocessable Entity
328	4	2026-04-05 07:47:37.446	\N	STARTED	0	0	\N
330	2	2026-04-05 07:47:58.085	2026-04-05 07:47:58.133	FAILED	0	0	API returned 422: Unprocessable Entity
331	3	2026-04-05 07:47:58.138	2026-04-05 07:47:58.187	FAILED	0	0	API returned 422: Unprocessable Entity
332	4	2026-04-05 07:47:58.193	2026-04-05 07:48:32.73	SUCCESS	0	300	\N
333	5	2026-04-05 07:47:59.635	2026-04-05 07:52:01.833	SUCCESS	2	63	\N
334	5	2026-04-05 07:48:32.738	2026-04-05 07:52:08.228	SUCCESS	1	57	\N
489	4	2026-04-05 18:40:31.606	\N	STARTED	0	0	\N
336	7	2026-04-05 07:52:08.565	2026-04-05 07:52:12.314	SUCCESS	0	21	\N
337	8	2026-04-05 07:52:12.319	2026-04-05 07:52:14.374	SUCCESS	0	120	\N
497	4	2026-04-06 07:33:24.04	2026-04-06 07:36:42.395	SUCCESS	0	300	\N
339	2	2026-04-05 07:59:06.624	2026-04-05 07:59:06.695	FAILED	0	0	API returned 422: Unprocessable Entity
340	3	2026-04-05 07:59:06.702	2026-04-05 07:59:06.836	FAILED	0	0	API returned 422: Unprocessable Entity
341	4	2026-04-05 07:59:06.844	2026-04-05 07:59:30.857	SUCCESS	0	300	\N
342	5	2026-04-05 07:59:30.867	2026-04-05 08:03:09.974	SUCCESS	0	64	\N
505	4	2026-04-06 08:31:40.16	2026-04-06 08:54:46.981	SUCCESS	0	300	\N
345	7	2026-04-05 08:03:10.455	2026-04-05 08:03:13.741	SUCCESS	0	21	\N
346	8	2026-04-05 08:03:13.747	2026-04-05 08:03:23.13	SUCCESS	0	120	\N
343	5	2026-04-05 08:01:07.8	2026-04-05 08:04:32.821	SUCCESS	0	62	\N
348	2	2026-04-05 08:16:24.757	2026-04-05 08:16:24.818	FAILED	0	0	API returned 422: Unprocessable Entity
349	3	2026-04-05 08:16:24.823	2026-04-05 08:16:24.925	FAILED	0	0	API returned 422: Unprocessable Entity
350	4	2026-04-05 08:16:24.934	\N	STARTED	0	0	\N
352	2	2026-04-05 08:16:35.626	2026-04-05 08:16:35.675	FAILED	0	0	API returned 422: Unprocessable Entity
353	3	2026-04-05 08:16:35.681	2026-04-05 08:16:35.734	FAILED	0	0	API returned 422: Unprocessable Entity
354	4	2026-04-05 08:16:35.741	2026-04-05 08:23:47.327	SUCCESS	0	300	\N
356	5	2026-04-05 08:23:47.334	\N	STARTED	0	0	\N
355	4	2026-04-05 08:17:19.843	2026-04-05 08:24:26.184	SUCCESS	0	300	\N
358	2	2026-04-05 08:25:23.641	2026-04-05 08:25:23.704	FAILED	0	0	API returned 422: Unprocessable Entity
359	3	2026-04-05 08:25:23.709	2026-04-05 08:25:23.821	FAILED	0	0	API returned 422: Unprocessable Entity
360	4	2026-04-05 08:25:23.829	2026-04-05 08:31:30.067	SUCCESS	0	300	\N
361	4	2026-04-05 08:25:33.575	2026-04-05 08:31:33.451	SUCCESS	0	300	\N
362	5	2026-04-05 08:31:30.073	2026-04-05 08:34:22.433	SUCCESS	0	53	\N
417	2	2026-04-05 12:28:27.52	2026-04-05 12:28:27.598	FAILED	0	0	API returned 422: Unprocessable Entity
364	7	2026-04-05 08:34:22.716	2026-04-05 08:34:24.659	SUCCESS	0	21	\N
365	8	2026-04-05 08:34:24.664	2026-04-05 08:34:26.748	SUCCESS	0	120	\N
367	2	2026-04-05 08:36:05.543	2026-04-05 08:36:05.658	FAILED	0	0	API returned 422: Unprocessable Entity
368	3	2026-04-05 08:36:05.666	2026-04-05 08:36:05.726	FAILED	0	0	API returned 422: Unprocessable Entity
369	4	2026-04-05 08:36:05.734	\N	STARTED	0	0	\N
371	2	2026-04-05 08:41:38.396	2026-04-05 08:41:38.566	FAILED	0	0	API returned 422: Unprocessable Entity
372	3	2026-04-05 08:41:38.575	2026-04-05 08:41:38.688	FAILED	0	0	API returned 422: Unprocessable Entity
374	4	2026-04-05 08:41:47.455	2026-04-05 09:18:46.845	SUCCESS	0	300	\N
373	4	2026-04-05 08:41:38.695	2026-04-05 09:19:23.493	SUCCESS	0	300	\N
375	5	2026-04-05 09:19:23.499	2026-04-05 09:21:53.587	SUCCESS	0	51	\N
377	7	2026-04-05 09:21:53.945	2026-04-05 09:21:55.95	SUCCESS	0	21	\N
378	8	2026-04-05 09:21:55.954	2026-04-05 09:22:05.71	SUCCESS	0	120	\N
380	2	2026-04-05 09:22:38.407	2026-04-05 09:22:38.484	FAILED	0	0	API returned 422: Unprocessable Entity
381	3	2026-04-05 09:22:38.491	2026-04-05 09:22:38.555	FAILED	0	0	API returned 422: Unprocessable Entity
382	4	2026-04-05 09:22:38.561	\N	STARTED	0	0	\N
384	2	2026-04-05 09:22:46.107	2026-04-05 09:22:46.17	FAILED	0	0	API returned 422: Unprocessable Entity
385	3	2026-04-05 09:22:46.177	2026-04-05 09:22:46.236	FAILED	0	0	API returned 422: Unprocessable Entity
386	4	2026-04-05 09:22:46.244	\N	STARTED	0	0	\N
387	4	2026-04-05 09:23:04.569	2026-04-05 09:38:08.548	SUCCESS	0	300	\N
390	2	2026-04-05 09:46:35.549	2026-04-05 09:46:35.852	FAILED	0	0	API returned 422: Unprocessable Entity
391	3	2026-04-05 09:46:35.861	2026-04-05 09:46:36.142	FAILED	0	0	API returned 422: Unprocessable Entity
393	4	2026-04-05 09:46:49.654	2026-04-05 12:07:29.34	SUCCESS	0	300	\N
392	4	2026-04-05 09:46:36.148	2026-04-05 12:08:43.415	SUCCESS	0	300	\N
394	5	2026-04-05 12:08:43.419	2026-04-05 12:14:56.988	SUCCESS	0	58	\N
418	3	2026-04-05 12:28:27.606	2026-04-05 12:28:27.676	FAILED	0	0	API returned 422: Unprocessable Entity
396	7	2026-04-05 12:14:58.732	2026-04-05 12:15:04.008	SUCCESS	0	21	\N
397	8	2026-04-05 12:15:04.013	2026-04-05 12:15:16.299	SUCCESS	0	120	\N
399	2	2026-04-05 12:17:15.496	2026-04-05 12:17:15.695	FAILED	0	0	API returned 422: Unprocessable Entity
400	3	2026-04-05 12:17:15.7	2026-04-05 12:17:15.929	FAILED	0	0	API returned 422: Unprocessable Entity
401	4	2026-04-05 12:17:15.936	\N	STARTED	0	0	\N
405	2	2026-04-05 12:17:40.162	2026-04-05 12:17:40.391	FAILED	0	0	API returned 422: Unprocessable Entity
406	3	2026-04-05 12:17:40.398	2026-04-05 12:17:41.373	FAILED	0	0	API returned 422: Unprocessable Entity
407	4	2026-04-05 12:17:41.381	\N	STARTED	0	0	\N
409	2	2026-04-05 12:17:52.913	2026-04-05 12:17:53.497	FAILED	0	0	API returned 422: Unprocessable Entity
410	3	2026-04-05 12:17:53.505	2026-04-05 12:17:54.476	FAILED	0	0	API returned 422: Unprocessable Entity
411	4	2026-04-05 12:17:54.484	\N	STARTED	0	0	\N
413	2	2026-04-05 12:18:03.852	2026-04-05 12:18:04.266	FAILED	0	0	API returned 422: Unprocessable Entity
414	3	2026-04-05 12:18:04.274	2026-04-05 12:18:04.872	FAILED	0	0	API returned 422: Unprocessable Entity
415	4	2026-04-05 12:18:04.883	\N	STARTED	0	0	\N
419	4	2026-04-05 12:28:27.684	\N	STARTED	0	0	\N
421	2	2026-04-05 12:28:38.863	2026-04-05 12:28:38.919	FAILED	0	0	API returned 422: Unprocessable Entity
422	3	2026-04-05 12:28:38.926	2026-04-05 12:28:38.98	FAILED	0	0	API returned 422: Unprocessable Entity
423	4	2026-04-05 12:28:38.987	\N	STARTED	0	0	\N
425	2	2026-04-05 12:28:44.579	2026-04-05 12:28:44.628	FAILED	0	0	API returned 422: Unprocessable Entity
426	3	2026-04-05 12:28:44.634	2026-04-05 12:28:44.685	FAILED	0	0	API returned 422: Unprocessable Entity
427	4	2026-04-05 12:28:44.691	\N	STARTED	0	0	\N
490	4	2026-04-05 18:48:12.34	\N	STARTED	0	0	\N
429	2	2026-04-05 12:28:50.331	2026-04-05 12:28:50.379	FAILED	0	0	API returned 422: Unprocessable Entity
430	3	2026-04-05 12:28:50.382	2026-04-05 12:28:50.43	FAILED	0	0	API returned 422: Unprocessable Entity
431	4	2026-04-05 12:28:50.434	2026-04-05 12:34:32.939	SUCCESS	0	300	\N
432	5	2026-04-05 12:34:32.943	2026-04-05 12:34:33.145	SUCCESS	0	0	\N
433	7	2026-04-05 12:34:33.147	2026-04-05 12:34:33.149	FAILED	0	0	fetch failed
434	8	2026-04-05 12:34:33.151	2026-04-05 12:34:33.153	FAILED	0	0	fetch failed
498	5	2026-04-06 07:36:42.398	2026-04-06 07:36:42.572	SUCCESS	0	0	\N
436	2	2026-04-05 13:17:51.398	2026-04-05 13:17:51.477	FAILED	0	0	API returned 422: Unprocessable Entity
437	3	2026-04-05 13:17:51.483	2026-04-05 13:17:51.582	FAILED	0	0	API returned 422: Unprocessable Entity
438	4	2026-04-05 13:17:51.588	\N	STARTED	0	0	\N
499	7	2026-04-06 07:36:42.574	2026-04-06 07:36:42.576	FAILED	0	0	fetch failed
440	2	2026-04-05 13:20:36.993	2026-04-05 13:20:37.054	FAILED	0	0	API returned 422: Unprocessable Entity
441	3	2026-04-05 13:20:37.06	2026-04-05 13:20:37.18	FAILED	0	0	API returned 422: Unprocessable Entity
442	4	2026-04-05 13:20:37.187	\N	STARTED	0	0	\N
500	8	2026-04-06 07:36:42.577	2026-04-06 07:36:42.579	FAILED	0	0	fetch failed
444	2	2026-04-05 13:20:45.659	2026-04-05 13:20:45.699	FAILED	0	0	API returned 422: Unprocessable Entity
445	3	2026-04-05 13:20:45.703	2026-04-05 13:20:45.759	FAILED	0	0	API returned 422: Unprocessable Entity
446	4	2026-04-05 13:20:45.765	\N	STARTED	0	0	\N
506	5	2026-04-06 08:54:46.984	2026-04-06 08:57:29.228	SUCCESS	1	62	\N
448	2	2026-04-05 13:21:03.894	2026-04-05 13:21:03.95	FAILED	0	0	API returned 422: Unprocessable Entity
449	3	2026-04-05 13:21:03.956	2026-04-05 13:21:04.006	FAILED	0	0	API returned 422: Unprocessable Entity
450	4	2026-04-05 13:21:04.011	\N	STARTED	0	0	\N
507	7	2026-04-06 08:57:29.23	2026-04-06 08:57:31.715	SUCCESS	0	22	\N
452	2	2026-04-05 13:23:27.588	2026-04-05 13:23:27.649	FAILED	0	0	API returned 422: Unprocessable Entity
453	3	2026-04-05 13:23:27.655	2026-04-05 13:23:27.705	FAILED	0	0	API returned 422: Unprocessable Entity
454	4	2026-04-05 13:23:27.713	\N	STARTED	0	0	\N
508	8	2026-04-06 08:57:31.72	2026-04-06 08:57:33.469	SUCCESS	0	120	\N
456	2	2026-04-05 13:23:50.185	2026-04-05 13:23:50.505	FAILED	0	0	API returned 422: Unprocessable Entity
457	3	2026-04-05 13:23:50.512	2026-04-05 13:23:50.561	FAILED	0	0	API returned 422: Unprocessable Entity
458	4	2026-04-05 13:23:50.568	\N	STARTED	0	0	\N
460	4	2026-04-05 13:27:51.676	2026-04-05 13:46:39.609	SUCCESS	0	300	\N
461	5	2026-04-05 13:46:39.616	2026-04-05 13:48:52.425	SUCCESS	0	55	\N
462	7	2026-04-05 13:48:52.429	2026-04-05 13:48:54.114	SUCCESS	0	21	\N
463	8	2026-04-05 13:48:54.118	2026-04-05 13:48:55.825	SUCCESS	0	120	\N
465	4	2026-04-05 13:53:53.917	\N	STARTED	0	0	\N
467	4	2026-04-05 13:54:00.602	2026-04-05 14:15:40.317	SUCCESS	0	300	\N
468	5	2026-04-05 14:15:40.325	2026-04-05 14:17:54.761	SUCCESS	4	52	\N
469	7	2026-04-05 14:17:54.765	2026-04-05 14:17:57.215	SUCCESS	0	21	\N
470	8	2026-04-05 14:17:57.22	2026-04-05 14:18:05.529	SUCCESS	0	120	\N
472	4	2026-04-05 14:40:30.241	\N	STARTED	0	0	\N
474	4	2026-04-05 14:40:39.338	2026-04-05 15:00:37.474	SUCCESS	0	300	\N
475	5	2026-04-05 15:00:37.483	2026-04-05 15:03:01.405	SUCCESS	1	50	\N
476	7	2026-04-05 15:03:01.408	2026-04-05 15:03:03.507	SUCCESS	0	21	\N
477	8	2026-04-05 15:03:03.511	2026-04-05 15:03:12.279	SUCCESS	0	120	\N
479	4	2026-04-05 17:58:53.064	\N	STARTED	0	0	\N
481	4	2026-04-05 18:04:12.306	\N	STARTED	0	0	\N
483	4	2026-04-05 18:04:26.958	\N	STARTED	0	0	\N
484	4	2026-04-05 18:08:02.933	\N	STARTED	0	0	\N
\.


--
-- Data for Name: user_sessions; Type: TABLE DATA; Schema: public; Owner: gojio
--

COPY public.user_sessions (session_id, user_id, issued_at, expires_at, is_active) FROM stdin;
dc91be18-ffb5-4cc7-9e45-3c3fdb17cbab	5	2026-03-28 03:17:34.014	2026-03-28 03:47:34.013	f
48085963-f667-4637-ad78-312d36fcb50d	5	2026-03-28 03:20:36.16	2026-03-28 03:50:36.159	t
2cfe73cb-18f8-4a31-a9e7-9d5a4ad59b03	5	2026-04-01 01:20:51.907	2026-04-01 01:50:51.906	f
9261e90e-76e2-4fa9-8134-ce99cd877c92	5	2026-04-01 01:50:04.719	2026-04-01 02:20:04.719	f
ee102865-a8c9-4697-8e83-deb40a8f6e88	5	2026-04-01 02:12:20.368	2026-04-01 02:42:20.367	t
51f8877e-d580-45df-bf0c-bf93a64416b7	5	2026-04-01 03:21:32.999	2026-04-01 03:51:32.998	t
7d514056-fd60-43e2-927b-d5fd7fb67103	5	2026-04-03 03:07:19.372	2026-04-03 03:37:19.371	t
2f8513d8-6441-4047-9e0a-c1e95c2468f8	5	2026-04-04 03:06:31.827	2026-04-04 03:36:31.827	t
7b3cd29c-dc07-4f62-aef9-23411a75bd1f	5	2026-04-04 07:12:26.627	2026-04-04 07:42:26.626	t
f311b005-ee4e-441c-9744-edcbbedb0c71	5	2026-04-04 14:42:01.84	2026-04-04 15:12:01.839	t
bbcc1cf7-1f91-47c0-90f0-b870fc4a9f34	5	2026-04-05 01:00:13.285	2026-04-05 01:30:13.284	t
c196639e-b6ff-472d-8d6d-f9ad03d1f8c3	5	2026-04-05 01:35:55.557	2026-04-05 02:05:55.557	t
f4690f09-dcb9-4878-8e7b-f02216ec5a96	5	2026-04-05 02:29:34.871	2026-04-05 02:59:34.87	t
b1b73b03-7285-4288-a8de-79c3fdad58da	5	2026-04-05 03:04:29.038	2026-04-05 03:34:29.038	t
7e5147a6-2089-4d63-a981-eba786514637	5	2026-04-05 03:44:13.221	2026-04-05 04:14:13.22	t
22bfa926-780f-42b6-b704-cba603c8333a	5	2026-04-05 04:25:53.991	2026-04-05 04:55:53.99	t
d4e56494-3b69-48c0-aa97-dbe57e343cf6	5	2026-04-05 06:59:06.047	2026-04-05 07:29:06.046	t
fe1d74c3-5284-4a42-94f6-a9950fbb4a59	5	2026-04-05 07:35:53.067	2026-04-05 08:05:53.066	t
4c077830-1c39-4379-8a46-5ec7c0733236	5	2026-04-05 08:06:39.837	2026-04-05 08:36:39.836	t
ac233e57-da16-4de1-9694-da426baf3fdd	5	2026-04-05 09:40:01.48	2026-04-05 10:10:01.479	t
c48130d1-e84d-44e4-a1c2-af34337a065d	5	2026-04-05 12:10:59.525	2026-04-05 12:40:59.524	t
9dd6b293-54a6-4509-bea8-6689b4cbc0d0	5	2026-04-05 13:16:29.028	2026-04-05 13:46:29.027	t
31353e66-6fa7-487c-94be-ddd2fb18ccbf	5	2026-04-05 13:49:28.094	2026-04-05 14:19:28.093	t
1106046b-7727-4711-a47c-a3db57ba6bfe	5	2026-04-05 14:20:48.488	2026-04-05 14:50:48.487	f
f0de6934-edfd-42ee-bb70-9750b6906f65	5	2026-04-05 14:48:39.169	2026-04-05 15:18:39.169	f
2f675d09-280d-4858-be8e-2c5b84e442b1	5	2026-04-05 14:54:51.124	2026-04-05 15:24:51.124	t
b149611e-f990-4a8c-8808-87b6b5c200fc	5	2026-04-05 15:33:55.822	2026-04-05 16:03:55.821	t
3afb5dab-7564-4333-af68-c5d9969a3451	5	2026-04-05 17:53:56.935	2026-04-05 18:23:56.935	f
7dcbb97b-61de-4c09-b60f-41f1c64f5f20	5	2026-04-05 18:21:19.504	2026-04-05 18:51:19.503	f
0ddf3d7c-26a4-46ed-983f-ff318a77b1f7	7	2026-04-05 18:22:08.567	2026-04-05 18:52:08.567	f
cf98e2d3-8796-4b7e-bf87-c0d641319157	5	2026-04-05 18:23:41.597	2026-04-05 18:53:41.596	t
d52634af-5d20-4d0c-983e-e1ca6440556a	5	2026-04-05 19:03:57.982	2026-04-05 19:33:57.981	t
21591598-3332-4820-bada-072a2af1ccb9	7	2026-04-06 07:06:41.724	2026-04-06 07:36:41.724	f
add55ec8-0fe6-4fda-a806-9c2093343220	8	2026-04-06 07:17:44.294	2026-04-06 07:47:44.294	f
6d4c9baf-f65b-411d-826a-376f0910fb63	5	2026-04-06 07:22:58.091	2026-04-06 07:52:58.091	f
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: gojio
--

COPY public.users (user_id, email, name, pw_hash, role, planning_area, profile_visibility, message_permission, location_sharing_enabled, created_at, updated_at, interest_preferences, organisation_name, is_verified, latitude, longitude) FROM stdin;
1	organiser@gojio.sg	Community Organiser	$2b$10$6aF08./rYWVVMJJMCJkvhO.aF//ym2nHHQ0Lc7iyK5Z701X/kABRK	ADMIN	Toa Payoh	PUBLIC	EVERYONE	t	2026-03-28 02:50:24.001	2026-03-28 02:50:24.001	{SPORTS,CULTURE}	\N	t	\N	\N
2	alice@example.com	Alice Tan	$2b$10$6aF08./rYWVVMJJMCJkvhO.aF//ym2nHHQ0Lc7iyK5Z701X/kABRK	USER	Toa Payoh	PUBLIC	EVERYONE	t	2026-03-28 02:50:24.037	2026-03-28 02:50:24.037	{SPORTS,WELLNESS}	\N	f	1.3343	103.847
3	bob@example.com	Bob Lim	$2b$10$6aF08./rYWVVMJJMCJkvhO.aF//ym2nHHQ0Lc7iyK5Z701X/kABRK	USER	Bishan	PUBLIC	EVERYONE	t	2026-03-28 02:50:24.04	2026-03-28 02:50:24.04	{CULTURE,ARTS}	\N	f	1.3526	103.8352
4	carol@example.com	Carol Wong	$2b$10$6aF08./rYWVVMJJMCJkvhO.aF//ym2nHHQ0Lc7iyK5Z701X/kABRK	USER	Hougang	PUBLIC	EVERYONE	t	2026-03-28 02:50:24.042	2026-03-28 02:50:24.042	{SPORTS,FAMILY}	\N	f	1.3612	103.8863
6	system@gojio.sg	GoJio System	$2b$10$1aKeiCMIf3vzEJHjJEFOBuqiwruLDL7Lwa62WFj8i67rA7VBXLXMO	ADMIN	Singapore	PUBLIC	EVERYONE	t	2026-04-01 01:18:56.254	2026-04-01 01:18:56.254	\N	\N	t	\N	\N
5	iangohyuhern@gmail.com	Ian	$2b$10$gB/CwsfvX1FTrw3EU2kRh.VAXg3Grn.v52UWa375etH/Mp7QOS39a	ADMIN	Bedok	PUBLIC	EVERYONE	t	2026-03-28 03:17:34.003	2026-03-28 03:17:34.003	{OTHER,EDUCATION,SPORTS,ARTS,CULTURE,FOOD,WELLNESS,FAMILY}	\N	f	\N	\N
7	chattybestie@gmail.com	Chatty	$2b$10$sQJwSU6SwR65auODvY1RVuKWt1.uLsZqKA/zSFHsPq/.rOsVw3lJq	USER	Bedok	PUBLIC	EVERYONE	t	2026-04-05 18:21:58.935	2026-04-05 18:21:58.935	{SPORTS,CULTURE}	\N	f	\N	\N
8	iangyh.ntu@gmail.com	Ian	$2b$10$OUSNV/mcCIB18LBR0XHx3.haf1wuxfBH3sLHFangF5ttNSoYyPgWW	USER	Bedok	PUBLIC	EVERYONE	t	2026-04-06 07:17:31.949	2026-04-06 07:17:31.949	{SPORTS,CULTURE}	\N	f	\N	\N
\.


--
-- Name: activities_activity_id_seq; Type: SEQUENCE SET; Schema: public; Owner: gojio
--

SELECT pg_catalog.setval('public.activities_activity_id_seq', 917, true);


--
-- Name: activity_images_image_id_seq; Type: SEQUENCE SET; Schema: public; Owner: gojio
--

SELECT pg_catalog.setval('public.activity_images_image_id_seq', 1, true);


--
-- Name: activity_import_records_import_record_id_seq; Type: SEQUENCE SET; Schema: public; Owner: gojio
--

SELECT pg_catalog.setval('public.activity_import_records_import_record_id_seq', 910, true);


--
-- Name: analytics_snapshots_snapshot_id_seq; Type: SEQUENCE SET; Schema: public; Owner: gojio
--

SELECT pg_catalog.setval('public.analytics_snapshots_snapshot_id_seq', 58, true);


--
-- Name: connection_members_connection_member_id_seq; Type: SEQUENCE SET; Schema: public; Owner: gojio
--

SELECT pg_catalog.setval('public.connection_members_connection_member_id_seq', 8, true);


--
-- Name: connection_requests_request_id_seq; Type: SEQUENCE SET; Schema: public; Owner: gojio
--

SELECT pg_catalog.setval('public.connection_requests_request_id_seq', 3, true);


--
-- Name: connections_connection_id_seq; Type: SEQUENCE SET; Schema: public; Owner: gojio
--

SELECT pg_catalog.setval('public.connections_connection_id_seq', 3, true);


--
-- Name: data_sources_data_source_id_seq; Type: SEQUENCE SET; Schema: public; Owner: gojio
--

SELECT pg_catalog.setval('public.data_sources_data_source_id_seq', 8, true);


--
-- Name: interests_interest_id_seq; Type: SEQUENCE SET; Schema: public; Owner: gojio
--

SELECT pg_catalog.setval('public.interests_interest_id_seq', 7, true);


--
-- Name: message_receipts_receipt_id_seq; Type: SEQUENCE SET; Schema: public; Owner: gojio
--

SELECT pg_catalog.setval('public.message_receipts_receipt_id_seq', 26, true);


--
-- Name: messages_message_id_seq; Type: SEQUENCE SET; Schema: public; Owner: gojio
--

SELECT pg_catalog.setval('public.messages_message_id_seq', 15, true);


--
-- Name: notifications_noti_id_seq; Type: SEQUENCE SET; Schema: public; Owner: gojio
--

SELECT pg_catalog.setval('public.notifications_noti_id_seq', 21, true);


--
-- Name: sync_logs_sync_log_id_seq; Type: SEQUENCE SET; Schema: public; Owner: gojio
--

SELECT pg_catalog.setval('public.sync_logs_sync_log_id_seq', 516, true);


--
-- Name: users_user_id_seq; Type: SEQUENCE SET; Schema: public; Owner: gojio
--

SELECT pg_catalog.setval('public.users_user_id_seq', 8, true);


--
-- Name: activities activities_pkey; Type: CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.activities
    ADD CONSTRAINT activities_pkey PRIMARY KEY (activity_id);


--
-- Name: activity_images activity_images_pkey; Type: CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.activity_images
    ADD CONSTRAINT activity_images_pkey PRIMARY KEY (image_id);


--
-- Name: activity_import_records activity_import_records_pkey; Type: CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.activity_import_records
    ADD CONSTRAINT activity_import_records_pkey PRIMARY KEY (import_record_id);


--
-- Name: analytics_snapshots analytics_snapshots_pkey; Type: CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.analytics_snapshots
    ADD CONSTRAINT analytics_snapshots_pkey PRIMARY KEY (snapshot_id);


--
-- Name: connection_members connection_members_pkey; Type: CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.connection_members
    ADD CONSTRAINT connection_members_pkey PRIMARY KEY (connection_member_id);


--
-- Name: connection_requests connection_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.connection_requests
    ADD CONSTRAINT connection_requests_pkey PRIMARY KEY (request_id);


--
-- Name: connections connections_pkey; Type: CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.connections
    ADD CONSTRAINT connections_pkey PRIMARY KEY (connection_id);


--
-- Name: data_sources data_sources_pkey; Type: CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.data_sources
    ADD CONSTRAINT data_sources_pkey PRIMARY KEY (data_source_id);


--
-- Name: interests interests_pkey; Type: CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.interests
    ADD CONSTRAINT interests_pkey PRIMARY KEY (interest_id);


--
-- Name: message_receipts message_receipts_pkey; Type: CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.message_receipts
    ADD CONSTRAINT message_receipts_pkey PRIMARY KEY (receipt_id);


--
-- Name: messages messages_pkey; Type: CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT messages_pkey PRIMARY KEY (message_id);


--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (noti_id);


--
-- Name: otp_challenges otp_challenges_pkey; Type: CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.otp_challenges
    ADD CONSTRAINT otp_challenges_pkey PRIMARY KEY (challenge_id);


--
-- Name: sync_logs sync_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.sync_logs
    ADD CONSTRAINT sync_logs_pkey PRIMARY KEY (sync_log_id);


--
-- Name: user_sessions user_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.user_sessions
    ADD CONSTRAINT user_sessions_pkey PRIMARY KEY (session_id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);


--
-- Name: activity_import_records_activity_id_key; Type: INDEX; Schema: public; Owner: gojio
--

CREATE UNIQUE INDEX activity_import_records_activity_id_key ON public.activity_import_records USING btree (activity_id);


--
-- Name: connection_members_connection_id_participant_id_key; Type: INDEX; Schema: public; Owner: gojio
--

CREATE UNIQUE INDEX connection_members_connection_id_participant_id_key ON public.connection_members USING btree (connection_id, participant_id);


--
-- Name: connections_created_from_request_id_key; Type: INDEX; Schema: public; Owner: gojio
--

CREATE UNIQUE INDEX connections_created_from_request_id_key ON public.connections USING btree (created_from_request_id);


--
-- Name: interests_participant_id_activity_id_key; Type: INDEX; Schema: public; Owner: gojio
--

CREATE UNIQUE INDEX interests_participant_id_activity_id_key ON public.interests USING btree (participant_id, activity_id);


--
-- Name: message_receipts_message_id_recipient_id_key; Type: INDEX; Schema: public; Owner: gojio
--

CREATE UNIQUE INDEX message_receipts_message_id_recipient_id_key ON public.message_receipts USING btree (message_id, recipient_id);


--
-- Name: otp_challenges_user_id_consumed_at_expires_at_idx; Type: INDEX; Schema: public; Owner: gojio
--

CREATE INDEX otp_challenges_user_id_consumed_at_expires_at_idx ON public.otp_challenges USING btree (user_id, consumed_at, expires_at);


--
-- Name: users_email_key; Type: INDEX; Schema: public; Owner: gojio
--

CREATE UNIQUE INDEX users_email_key ON public.users USING btree (email);


--
-- Name: activities activities_data_source_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.activities
    ADD CONSTRAINT activities_data_source_id_fkey FOREIGN KEY (data_source_id) REFERENCES public.data_sources(data_source_id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: activities activities_organiser_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.activities
    ADD CONSTRAINT activities_organiser_id_fkey FOREIGN KEY (organiser_id) REFERENCES public.users(user_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: activity_images activity_images_activity_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.activity_images
    ADD CONSTRAINT activity_images_activity_id_fkey FOREIGN KEY (activity_id) REFERENCES public.activities(activity_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: activity_import_records activity_import_records_activity_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.activity_import_records
    ADD CONSTRAINT activity_import_records_activity_id_fkey FOREIGN KEY (activity_id) REFERENCES public.activities(activity_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: activity_import_records activity_import_records_data_source_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.activity_import_records
    ADD CONSTRAINT activity_import_records_data_source_id_fkey FOREIGN KEY (data_source_id) REFERENCES public.data_sources(data_source_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: analytics_snapshots analytics_snapshots_activity_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.analytics_snapshots
    ADD CONSTRAINT analytics_snapshots_activity_id_fkey FOREIGN KEY (activity_id) REFERENCES public.activities(activity_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: connection_members connection_members_connection_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.connection_members
    ADD CONSTRAINT connection_members_connection_id_fkey FOREIGN KEY (connection_id) REFERENCES public.connections(connection_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: connection_members connection_members_participant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.connection_members
    ADD CONSTRAINT connection_members_participant_id_fkey FOREIGN KEY (participant_id) REFERENCES public.users(user_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: connection_requests connection_requests_activity_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.connection_requests
    ADD CONSTRAINT connection_requests_activity_id_fkey FOREIGN KEY (activity_id) REFERENCES public.activities(activity_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: connection_requests connection_requests_receiver_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.connection_requests
    ADD CONSTRAINT connection_requests_receiver_id_fkey FOREIGN KEY (receiver_id) REFERENCES public.users(user_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: connection_requests connection_requests_sender_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.connection_requests
    ADD CONSTRAINT connection_requests_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES public.users(user_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: connections connections_activity_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.connections
    ADD CONSTRAINT connections_activity_id_fkey FOREIGN KEY (activity_id) REFERENCES public.activities(activity_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: connections connections_created_from_request_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.connections
    ADD CONSTRAINT connections_created_from_request_id_fkey FOREIGN KEY (created_from_request_id) REFERENCES public.connection_requests(request_id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: interests interests_activity_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.interests
    ADD CONSTRAINT interests_activity_id_fkey FOREIGN KEY (activity_id) REFERENCES public.activities(activity_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: interests interests_participant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.interests
    ADD CONSTRAINT interests_participant_id_fkey FOREIGN KEY (participant_id) REFERENCES public.users(user_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: message_receipts message_receipts_message_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.message_receipts
    ADD CONSTRAINT message_receipts_message_id_fkey FOREIGN KEY (message_id) REFERENCES public.messages(message_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: messages messages_connection_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT messages_connection_id_fkey FOREIGN KEY (connection_id) REFERENCES public.connections(connection_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: messages messages_sender_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT messages_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES public.users(user_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: notifications notifications_recipient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_recipient_id_fkey FOREIGN KEY (recipient_id) REFERENCES public.users(user_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: otp_challenges otp_challenges_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.otp_challenges
    ADD CONSTRAINT otp_challenges_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: sync_logs sync_logs_data_source_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.sync_logs
    ADD CONSTRAINT sync_logs_data_source_id_fkey FOREIGN KEY (data_source_id) REFERENCES public.data_sources(data_source_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: user_sessions user_sessions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: gojio
--

ALTER TABLE ONLY public.user_sessions
    ADD CONSTRAINT user_sessions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: gojio
--

REVOKE USAGE ON SCHEMA public FROM PUBLIC;


--
-- PostgreSQL database dump complete
--

