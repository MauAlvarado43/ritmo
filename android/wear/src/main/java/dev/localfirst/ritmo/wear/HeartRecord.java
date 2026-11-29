package dev.localfirst.ritmo.wear;
import androidx.annotation.NonNull;
import androidx.room.Entity;
import androidx.room.PrimaryKey;

@Entity(tableName = "heart_samples")
public class HeartRecord {
    @PrimaryKey @NonNull public String id = "";
    @NonNull public String payloadJson = "";
    @NonNull public String sha256 = "";
    public long measuredAtMs;
    public boolean acknowledged;
}
