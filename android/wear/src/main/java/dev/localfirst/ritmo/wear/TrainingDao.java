package dev.localfirst.ritmo.wear;
import androidx.room.*;
import java.util.List;

@Dao
public interface TrainingDao {
    @Insert(onConflict = OnConflictStrategy.REPLACE) void save(TrainingRecord record);
    @Query("SELECT * FROM training_records WHERE id=:id") TrainingRecord get(String id);
    @Query("DELETE FROM training_records WHERE id=:id") void remove(String id);
    @Query("SELECT * FROM training_records WHERE kind='session' ORDER BY rowid DESC") List<TrainingRecord> sessions();
    @Query("SELECT * FROM training_records WHERE kind IN ('session','entry','control') AND revision>acknowledgedRevision") List<TrainingRecord> pending();
    @Query("UPDATE training_records SET acknowledgedRevision=:revision WHERE id=:id AND revision=:revision AND sha256=:hash") int ack(String id, int revision, String hash);
}
