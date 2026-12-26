CREATE TABLE IF NOT EXISTS rc_merryweather_sessions (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, session_id VARCHAR(64) UNIQUE NOT NULL,
 leader_citizenid VARCHAR(64), leader_name VARCHAR(128), mode VARCHAR(12), difficulty VARCHAR(40),
 participant_count INT, total_kills INT DEFAULT 0, waves_completed INT DEFAULT 0,
 total_reward INT DEFAULT 0, status VARCHAR(24), failure_reason VARCHAR(255),
 started_at DATETIME, deadline_at DATETIME, ended_at DATETIME, INDEX(status,started_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS rc_merryweather_participants (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, session_id VARCHAR(64) NOT NULL,
 citizenid VARCHAR(64) NOT NULL, cooldown_key VARCHAR(100), character_name VARCHAR(128), is_leader BOOLEAN,
 kills INT DEFAULT 0, headshots INT DEFAULT 0, bodyshots INT DEFAULT 0, other_kills INT DEFAULT 0,
 deaths INT DEFAULT 0, highest_kill_streak INT DEFAULT 0, waves_survived INT DEFAULT 0,
 survival_status VARCHAR(24) DEFAULT 'Alive', reward INT DEFAULT 0, payment_status VARCHAR(24) DEFAULT 'none',
 UNIQUE(session_id,citizenid), INDEX(citizenid)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS rc_merryweather_cooldowns (
 identifier VARCHAR(100), cooldown_type VARCHAR(16), expires_at BIGINT NOT NULL,
 created_at DATETIME DEFAULT CURRENT_TIMESTAMP, PRIMARY KEY(identifier,cooldown_type), INDEX(expires_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS rc_merryweather_payments (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, session_id VARCHAR(64) NOT NULL, citizenid VARCHAR(64) NOT NULL,
 amount INT, payment_type VARCHAR(32), payment_status VARCHAR(24), transaction_reference VARCHAR(150) UNIQUE,
 created_at DATETIME DEFAULT CURRENT_TIMESTAMP, completed_at DATETIME,
 UNIQUE(session_id,citizenid), INDEX(payment_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
