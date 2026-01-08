#!/bin/bash

# ===== Global Config =====
export PATH=${PWD}/../bin:${PWD}:$PATH
export FABRIC_CFG_PATH=${PWD}/../config/
export CORE_PEER_TLS_ENABLED=true

export ORDERER_CA=${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem
export ORDERER_ADDRESS=localhost:7050

export CORE_PEER_TLS_ROOTCERT_FILE_ORG1=${PWD}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt
export CORE_PEER_TLS_ROOTCERT_FILE_ORG2=${PWD}/organizations/peerOrganizations/org2.example.com/peers/peer0.org2.example.com/tls/ca.crt

CHANNEL_NAME="mychannel"
CHAINCODE_NAME="EMRClient"
CHAINCODE_VERSION="1"
CHAINCODE_PATH="/home/labuser/eclipse-workspace/EMRClient/lib/build/install/lib"
CHAINCODE_LANG="java"
CHAINCODE_LABEL="EMRClient_1"

# ===== Env Vars for Orgs =====
setEnvVarsForPeer0Org1() {
    export CORE_PEER_LOCALMSPID="Org1MSP"
    export CORE_PEER_TLS_ROOTCERT_FILE=${CORE_PEER_TLS_ROOTCERT_FILE_ORG1}
    export CORE_PEER_MSPCONFIGPATH=${PWD}/organizations/peerOrganizations/org1.example.com/users/Admin@org1.example.com/msp
    export CORE_PEER_ADDRESS=localhost:7051
}

setEnvVarsForPeer0Org2() {
    export CORE_PEER_LOCALMSPID="Org2MSP"
    export CORE_PEER_TLS_ROOTCERT_FILE=${CORE_PEER_TLS_ROOTCERT_FILE_ORG2}
    export CORE_PEER_MSPCONFIGPATH=${PWD}/organizations/peerOrganizations/org2.example.com/users/Admin@org2.example.com/msp
    export CORE_PEER_ADDRESS=localhost:9051
}

# ===== Chaincode Lifecycle =====
packageChaincode() {
    echo "===== Packaging Chaincode on peer0.org1 ====="
    rm -rf ${CHAINCODE_NAME}.tar.gz
    setEnvVarsForPeer0Org1
    peer lifecycle chaincode package ${CHAINCODE_NAME}.tar.gz \
        --path ${CHAINCODE_PATH} --lang ${CHAINCODE_LANG} --label ${CHAINCODE_LABEL}
    echo "===== Chaincode packaged ====="
}

installChaincode() {
    echo "===== Installing Chaincode on peer0.org1 ====="
    setEnvVarsForPeer0Org1
    peer lifecycle chaincode install ${CHAINCODE_NAME}.tar.gz \
        --peerAddresses $CORE_PEER_ADDRESS --tlsRootCertFiles $CORE_PEER_TLS_ROOTCERT_FILE_ORG1

    echo "===== Installing Chaincode on peer0.org2 ====="
    setEnvVarsForPeer0Org2
    peer lifecycle chaincode install ${CHAINCODE_NAME}.tar.gz \
        --peerAddresses $CORE_PEER_ADDRESS --tlsRootCertFiles $CORE_PEER_TLS_ROOTCERT_FILE_ORG2
}

queryInstalled() {
    echo "===== Querying Installed Chaincode on peer0.org1 ====="
    setEnvVarsForPeer0Org1
    peer lifecycle chaincode queryinstalled \
        --peerAddresses $CORE_PEER_ADDRESS --tlsRootCertFiles $CORE_PEER_TLS_ROOTCERT_FILE_ORG1 >&log.txt
    cat log.txt
    PACKAGE_ID=$(sed -n "/${CHAINCODE_LABEL}/{s/^Package ID: //; s/, Label:.*$//;p;}" log.txt)
    echo "PackageID is ${PACKAGE_ID}"
}

approveForMyOrg1() {
    echo "===== Approving Chaincode for Org1 ====="
    setEnvVarsForPeer0Org1
    peer lifecycle chaincode approveformyorg -o $ORDERER_ADDRESS \
        --ordererTLSHostnameOverride orderer.example.com --tls --cafile $ORDERER_CA \
        --channelID ${CHANNEL_NAME} --name ${CHAINCODE_NAME} --version ${CHAINCODE_VERSION} \
        --init-required --package-id ${PACKAGE_ID} --sequence 1
}

approveForMyOrg2() {
    echo "===== Approving Chaincode for Org2 ====="
    setEnvVarsForPeer0Org2
    peer lifecycle chaincode approveformyorg -o $ORDERER_ADDRESS \
        --ordererTLSHostnameOverride orderer.example.com --tls --cafile $ORDERER_CA \
        --channelID ${CHANNEL_NAME} --name ${CHAINCODE_NAME} --version ${CHAINCODE_VERSION} \
        --init-required --package-id ${PACKAGE_ID} --sequence 1
}

checkCommitReadynessForOrg1() {
    echo "===== Checking Commit Readiness for Org1 ====="
    setEnvVarsForPeer0Org1
    peer lifecycle chaincode checkcommitreadiness \
        --channelID ${CHANNEL_NAME} --name ${CHAINCODE_NAME} --version ${CHAINCODE_VERSION} \
        --sequence 1 --output json --init-required
}

checkCommitReadynessForOrg2() {
    echo "===== Checking Commit Readiness for Org2 ====="
    setEnvVarsForPeer0Org2
    peer lifecycle chaincode checkcommitreadiness \
        --channelID ${CHANNEL_NAME} --name ${CHAINCODE_NAME} --version ${CHAINCODE_VERSION} \
        --sequence 1 --output json --init-required
}

commitChaincodeDefination() {
    echo "===== Committing Chaincode Definition ====="
    setEnvVarsForPeer0Org1
    peer lifecycle chaincode commit -o $ORDERER_ADDRESS \
        --ordererTLSHostnameOverride orderer.example.com --tls $CORE_PEER_TLS_ENABLED \
        --cafile $ORDERER_CA --channelID ${CHANNEL_NAME} --name ${CHAINCODE_NAME} \
        --peerAddresses localhost:7051 --tlsRootCertFiles $CORE_PEER_TLS_ROOTCERT_FILE_ORG1 \
        --peerAddresses localhost:9051 --tlsRootCertFiles $CORE_PEER_TLS_ROOTCERT_FILE_ORG2 \
        --version ${CHAINCODE_VERSION} --sequence 1 --init-required
}

queryCommitted() {
    echo "===== Query Committed Chaincode ====="
    setEnvVarsForPeer0Org1
    peer lifecycle chaincode querycommitted --channelID ${CHANNEL_NAME} --name ${CHAINCODE_NAME}
}

chaincodeInvokeInit() {
    echo "===== Initializing Chaincode ====="
    setEnvVarsForPeer0Org1
    peer chaincode invoke -o $ORDERER_ADDRESS \
        --ordererTLSHostnameOverride orderer.example.com --tls $CORE_PEER_TLS_ENABLED \
        --cafile $ORDERER_CA -C ${CHANNEL_NAME} --name ${CHAINCODE_NAME} \
        --peerAddresses localhost:7051 --tlsRootCertFiles $CORE_PEER_TLS_ROOTCERT_FILE_ORG1 \
        --peerAddresses localhost:9051 --tlsRootCertFiles $CORE_PEER_TLS_ROOTCERT_FILE_ORG2 \
        --isInit -c '{"Args":[]}'
}

chaincodeCreateRecord() {
    echo "===== Invoking CreateMedicalRecord Function ====="
    setEnvVarsForPeer0Org1
    peer chaincode invoke -o $ORDERER_ADDRESS \
        --ordererTLSHostnameOverride orderer.example.com --tls $CORE_PEER_TLS_ENABLED \
        --cafile $ORDERER_CA -C ${CHANNEL_NAME} --name ${CHAINCODE_NAME} \
        --peerAddresses localhost:7051 --tlsRootCertFiles $CORE_PEER_TLS_ROOTCERT_FILE_ORG1 \
        --peerAddresses localhost:9051 --tlsRootCertFiles $CORE_PEER_TLS_ROOTCERT_FILE_ORG2 \
        -c '{"Args":["createMedicalRecord", "REC002", "P002", "Jane Smith", "Diabetes", "Insulin therapy", "2025-10-12", "DR002"]}'
}

chaincodeQueryRecord() {
    echo "===== Query Medical Record By ID ====="
    setEnvVarsForPeer0Org1
    peer chaincode invoke -o $ORDERER_ADDRESS \
        --ordererTLSHostnameOverride orderer.example.com --tls $CORE_PEER_TLS_ENABLED \
        --cafile $ORDERER_CA -C ${CHANNEL_NAME} --name ${CHAINCODE_NAME} \
        --peerAddresses localhost:7051 --tlsRootCertFiles $CORE_PEER_TLS_ROOTCERT_FILE_ORG1 \
        --peerAddresses localhost:9051 --tlsRootCertFiles $CORE_PEER_TLS_ROOTCERT_FILE_ORG2 \
        -c '{"Args":["queryMedicalRecord", "REC002"]}'
}

# ===== Execution Flow =====
packageChaincode
installChaincode
queryInstalled
approveForMyOrg1
checkCommitReadynessForOrg1
approveForMyOrg2
checkCommitReadynessForOrg2
commitChaincodeDefination
queryCommitted

sleep 5
chaincodeInvokeInit

sleep 5
chaincodeCreateRecord

sleep 5
chaincodeQueryRecord
