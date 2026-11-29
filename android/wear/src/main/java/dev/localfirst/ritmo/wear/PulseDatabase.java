package dev.localfirst.ritmo.wear;
import androidx.room.Database;
import androidx.room.RoomDatabase;

@Database(entities = {HeartRecord.class, TrainingRecord.class}, version = 2, exportSchema = true)
public abstract class PulseDatabase extends RoomDatabase {
    public abstract PulseDao samples();
    public abstract TrainingDao training();
}
