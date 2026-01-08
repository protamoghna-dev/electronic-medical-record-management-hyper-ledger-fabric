package _EMRClient;

import org.hyperledger.fabric.contract.Context;
import org.hyperledger.fabric.contract.ContractInterface;
import org.hyperledger.fabric.contract.annotation.Contract;
import org.hyperledger.fabric.contract.annotation.Default;
import org.hyperledger.fabric.contract.annotation.Info;
import org.hyperledger.fabric.contract.annotation.Transaction;
import org.hyperledger.fabric.shim.ChaincodeException;
import org.hyperledger.fabric.shim.ChaincodeStub;
import com.owlike.genson.Genson;

@Contract(
    name = "EMRManagement",
    info = @Info(
        title = "Electronic Medical Records contract",
        description = "A blockchain-based EMR management chaincode",
        version = "0.0.1-SNAPSHOT"))

@Default
public final class EMRContract implements ContractInterface {
    private final Genson genson = new Genson();
    
    private enum EMRErrors {
        RECORD_NOT_FOUND,
        RECORD_ALREADY_EXISTS
    }

    /**
     * Initialize the ledger with a sample medical record
     *
     * @param ctx the transaction context
     */
    @Transaction()
    public void initLedger(final Context ctx) {
        ChaincodeStub stub = ctx.getStub();
        MedicalRecord record = new MedicalRecord("REC001", "P001", "John Doe", 
                                                 "Hypertension", "Medication prescribed", 
                                                 "2025-10-10", "DR001");
        String recordState = genson.serialize(record);
        stub.putStringState("REC001", recordState);
    }

    /**
     * Create a new medical record on the ledger
     *
     * @param ctx the transaction context
     * @param recordId the unique record ID
     * @param patientId the patient ID
     * @param patientName the patient name
     * @param diagnosis the diagnosis
     * @param treatment the treatment prescribed
     * @param dateOfVisit the date of visit
     * @param doctorId the doctor ID
     * @return the created MedicalRecord
     */
    @Transaction()
    public MedicalRecord createMedicalRecord(final Context ctx, final String recordId,
                                            final String patientId, final String patientName,
                                            final String diagnosis, final String treatment,
                                            final String dateOfVisit, final String doctorId) {
        ChaincodeStub stub = ctx.getStub();
        String recordState = stub.getStringState(recordId);
        
        if (!recordState.isEmpty()) {
            String errorMessage = String.format("Medical Record %s already exists", recordId);
            System.out.println(errorMessage);
            throw new ChaincodeException(errorMessage, EMRErrors.RECORD_ALREADY_EXISTS.toString());
        }
        
        MedicalRecord record = new MedicalRecord(recordId, patientId, patientName, 
                                                diagnosis, treatment, dateOfVisit, doctorId);
        recordState = genson.serialize(record);
        stub.putStringState(recordId, recordState);
        return record;
    }

    /**
     * Retrieve a medical record by record ID from the ledger
     *
     * @param ctx the transaction context
     * @param recordId the record ID
     * @return the MedicalRecord found on the ledger
     */
    @Transaction()
    public MedicalRecord queryMedicalRecord(final Context ctx, final String recordId) {
        ChaincodeStub stub = ctx.getStub();
        String recordState = stub.getStringState(recordId);

        if (recordState.isEmpty()) {
            String errorMessage = String.format("Medical Record %s does not exist", recordId);
            System.out.println(errorMessage);
            throw new ChaincodeException(errorMessage, EMRErrors.RECORD_NOT_FOUND.toString());
        }
        
        MedicalRecord record = genson.deserialize(recordState, MedicalRecord.class);
        return record;
    }

    /**
     * Update an existing medical record with new diagnosis and treatment
     *
     * @param ctx the transaction context
     * @param recordId the record ID
     * @param newDiagnosis the updated diagnosis
     * @param newTreatment the updated treatment
     * @param newDateOfVisit the new date of visit
     * @param doctorId the doctor ID making the update
     * @return the updated MedicalRecord
     */
    @Transaction()
    public MedicalRecord updateMedicalRecord(final Context ctx, final String recordId,
                                            final String newDiagnosis, final String newTreatment,
                                            final String newDateOfVisit, final String doctorId) {
        ChaincodeStub stub = ctx.getStub();
        String recordState = stub.getStringState(recordId);
        
        if (recordState.isEmpty()) {
            String errorMessage = String.format("Medical Record %s does not exist", recordId);
            System.out.println(errorMessage);
            throw new ChaincodeException(errorMessage, EMRErrors.RECORD_NOT_FOUND.toString());
        }
        
        MedicalRecord existingRecord = genson.deserialize(recordState, MedicalRecord.class);
        MedicalRecord updatedRecord = new MedicalRecord(
            existingRecord.getRecordId(),
            existingRecord.getPatientId(),
            existingRecord.getPatientName(),
            newDiagnosis,
            newTreatment,
            newDateOfVisit,
            doctorId
        );
        
        String newRecordState = genson.serialize(updatedRecord);
        stub.putStringState(recordId, newRecordState);
        return updatedRecord;
    }

    /**
     * Query all medical records for a specific patient
     *
     * @param ctx the transaction context
     * @param patientId the patient ID
     * @return string representation of all records for the patient
     */
    @Transaction()
    public String queryRecordsByPatient(final Context ctx, final String patientId) {
        ChaincodeStub stub = ctx.getStub();
        StringBuilder results = new StringBuilder("[");
        boolean first = true;
        
        // This is a simple implementation. In production, you'd use rich queries
        // For demonstration purposes, this shows the pattern
        String recordState = stub.getStringState(patientId);
        if (!recordState.isEmpty()) {
            if (!first) {
                results.append(",");
            }
            results.append(recordState);
            first = false;
        }
        
        results.append("]");
        return results.toString();
    }
}
