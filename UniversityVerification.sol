// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/*
    ============================================================
        UNIVERSITY CERTIFICATE VERIFICATION SMART CONTRACT

        Features:
        - Admin (university) as owner
        - Issue certificates to students
        - Store basic details: student name, course, grade, year
        - Verify certificate by ID or by student address
        - Revoke certificate if needed
        - Events can be listened to by frontend
    ============================================================
*/

contract UniversityCertificates {

    // --------- OWNER (ADMIN) ----------
    address public admin;

    constructor() {
        admin = msg.sender; // deployer becomes admin
    }

    modifier onlyAdmin() {
        require(msg.sender == admin, "NOT ADMIN");
        _;
    }

    // --------- DATA STRUCTURES --------

    enum CertStatus { Active, Revoked }

    struct Certificate {
        uint256 certId;
        string studentName;
        string courseName;
        string grade;
        uint16 yearOfPassing;
        address studentWallet;   // optional: student's wallet address
        CertStatus status;
        uint256 issuedAt;
    }

    // auto-increment id
    uint256 private nextCertId = 1;

    // certId => Certificate
    mapping(uint256 => Certificate) public certificates;

    // student wallet => list of cert ids
    mapping(address => uint256[]) public certificatesOf;

    // --------- EVENTS (for frontend) -----

    event CertificateIssued(uint256 certId, address indexed studentWallet);
    event CertificateRevoked(uint256 certId);

    // --------- CORE FUNCTIONS -----------

    /// @notice Issue a new certificate to a student
    function issueCertificate(
        string memory studentName,
        string memory courseName,
        string memory grade,
        uint16 yearOfPassing,
        address studentWallet
    )
        public
        onlyAdmin
    {
        uint256 certId = nextCertId;

        certificates[certId] = Certificate({
            certId: certId,
            studentName: studentName,
            courseName: courseName,
            grade: grade,
            yearOfPassing: yearOfPassing,
            studentWallet: studentWallet,
            status: CertStatus.Active,
            issuedAt: block.timestamp
        });

        certificatesOf[studentWallet].push(certId);

        emit CertificateIssued(certId, studentWallet);

        nextCertId++;
    }

    /// @notice Revoke a certificate (e.g. issued by mistake)
    function revokeCertificate(uint256 certId) public onlyAdmin {
        require(certId > 0 && certId < nextCertId, "INVALID CERT ID");
        require(certificates[certId].status == CertStatus.Active, "ALREADY REVOKED");

        certificates[certId].status = CertStatus.Revoked;

        emit CertificateRevoked(certId);
    }

    /// @notice Verify if a certificate is valid (Active)
    function verifyCertificate(uint256 certId)
        public
        view
        returns (bool isValid, Certificate memory cert)
    {
        if (certId == 0 || certId >= nextCertId) {
            return (false, cert); // default empty cert
        }

        cert = certificates[certId];
        isValid = (cert.status == CertStatus.Active);
    }

    /// @notice Get all certificate IDs of a student wallet
    function getCertificatesOf(address studentWallet)
        public
        view
        returns (uint256[] memory)
    {
        return certificatesOf[studentWallet];
    }
}
