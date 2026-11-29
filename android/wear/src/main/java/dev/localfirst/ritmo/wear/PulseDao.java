package dev.localfirst.ritmo.wear;
import androidx.room.Dao;
import androidx.room.Insert;
import androidx.room.Query;
import java.util.List;

@Dao
public interface PulseDao {
    @Insert void insert(HeartRecord value);
    @Query("SELECT * FROM heart_samples WHERE acknowledged = 0 ORDER BY measuredAtMs LIMIT 200") List<HeartRecord> pending();
    @Query("SELECT * FROM heart_samples WHERE id = :id LIMIT 1") HeartRecord get(String id);
    @Query("UPDATE heart_samples SET acknowledged = 1 WHERE id = :id AND sha256 = :hash") int acknowledge(String id, String hash);
    @Query("SELECT COUNT(*) FROM heart_samples WHERE acknowledged = 0") int pendingCount();
}
