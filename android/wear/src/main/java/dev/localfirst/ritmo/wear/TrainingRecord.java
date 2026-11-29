package dev.localfirst.ritmo.wear;
import androidx.annotation.NonNull;
import androidx.room.Entity;
import androidx.room.PrimaryKey;

@Entity(tableName = "training_records")
public class TrainingRecord {
    @PrimaryKey @NonNull public String id = "";
    @NonNull public String kind = "";
    @NonNull public String payloadJson = "";
    @NonNull public String sha256 = "";
    public int revision;
    public int acknowledgedRevision;
}
