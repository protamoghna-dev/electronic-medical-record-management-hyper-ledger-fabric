
package _EMRClient;

import com.owlike.genson.annotation.JsonProperty;
import org.hyperledger.fabric.contract.annotation.DataType;
import org.hyperledger.fabric.contract.annotation.Property;
import java.util.Objects;

@DataType()
public final class MedicalRecord {
    @Property()
    private final String recordId;
    
    @Property()
    private final String patientId;
    
    @Property()
    private final String patientName;
    
    @Property()
    private final String diagnosis;
    
    @Property()
    private final String treatment;
    
    @Property()
    private final String dateOfVisit;
    
    @Property()
    private final String doctorId;

    public String getRecordId() {
        return recordId;
    }

    public String getPatientId() {
        return patientId;
    }

    public String getPatientName() {
        return patientName;
    }

    public String getDiagnosis() {
        return diagnosis;
    }

    public String getTreatment() {
        return treatment;
    }

    public String getDateOfVisit() {
        return dateOfVisit;
    }

    public String getDoctorId() {
        return doctorId;
    }

    public MedicalRecord(@JsonProperty("recordId") final String recordId,
                        @JsonProperty("patientId") final String patientId,
                        @JsonProperty("patientName") final String patientName,
                        @JsonProperty("diagnosis") final String diagnosis,
                        @JsonProperty("treatment") final String treatment,
                        @JsonProperty("dateOfVisit") final String dateOfVisit,
                        @JsonProperty("doctorId") final String doctorId) {
        this.recordId = recordId;
        this.patientId = patientId;
        this.patientName = patientName;
        this.diagnosis = diagnosis;
        this.treatment = treatment;
        this.dateOfVisit = dateOfVisit;
        this.doctorId = doctorId;
    }

    @Override
    public boolean equals(final Object obj) {
        if (this == obj) {
            return true;
        }
        if ((obj == null) || (getClass() != obj.getClass())) {
            return false;
        }
        MedicalRecord other = (MedicalRecord) obj;
        return Objects.deepEquals(
            new String[] { getRecordId(), getPatientId(), getPatientName(), 
                          getDiagnosis(), getTreatment(), getDateOfVisit(), getDoctorId() },
            new String[] { other.getRecordId(), other.getPatientId(), other.getPatientName(),
                          other.getDiagnosis(), other.getTreatment(), other.getDateOfVisit(), 
                          other.getDoctorId() }
        );
    }

    @Override
    public int hashCode() {
        return Objects.hash(getRecordId(), getPatientId(), getPatientName(), 
                           getDiagnosis(), getTreatment(), getDateOfVisit(), getDoctorId());
    }

    @Override
    public String toString() {
        return this.getClass().getSimpleName() + "@" + Integer.toHexString(hashCode()) 
            + " [recordId=" + recordId 
            + ", patientId=" + patientId 
            + ", patientName=" + patientName
            + ", diagnosis=" + diagnosis 
            + ", treatment=" + treatment 
            + ", dateOfVisit=" + dateOfVisit
            + ", doctorId=" + doctorId + "]";
    }
}
