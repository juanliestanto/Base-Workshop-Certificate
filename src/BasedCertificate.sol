// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721Burnable.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract BasedCertificate is ERC721, ERC721URIStorage, ERC721Burnable, Ownable {
    uint256 private _nextTokenId;

    struct CertificateData {
        string recipientName;
        string course;
        string issuer;
        uint256 issuedDate;
        bool valid;
    }

    mapping(uint256 => CertificateData) public certificates;
    mapping(address => uint256[]) public ownerCertificates;
    mapping(bytes32 => uint256) public certHashToTokenId;

    event CertificateIssued(
        uint256 indexed tokenId,
        address recipient,
        string course,
        string issuer
    );
    event CertificateRevoked(uint256 indexed tokenId);
    event CertificateUpdated(uint256 indexed tokenId, string newCourse);

    constructor() ERC721("Based Certificate", "BCERT") Ownable(msg.sender) {}

    function issueCertificate(
        address to,
        string memory recipientName,
        string memory course,
        string memory issuer,
        string memory uri
    ) public onlyOwner {
        require(to != address(0), "BCERT: invalid recipient");
      
        bytes32 certHash = keccak256(abi.encodePacked(recipientName, course, issuer));
        require(certHashToTokenId[certHash] == 0, "BCERT: certificate already issued");
        
        uint256 tokenId = ++_nextTokenId;
        _safeMint(to, tokenId);
        
        _setTokenURI(tokenId, uri);
       
        certificates[tokenId] = CertificateData({
            recipientName: recipientName,
            course: course,
            issuer: issuer,
            issuedDate: block.timestamp,
            valid: true
        });
        
        ownerCertificates[to].push(tokenId);
        certHashToTokenId[certHash] = tokenId;
        
        emit CertificateIssued(tokenId, to, course, issuer);
    }

    function revokeCertificate(uint256 tokenId) public onlyOwner {
        require(_ownerOf(tokenId) != address(0), "BCERT: token does not exist");
        require(certificates[tokenId].valid, "BCERT: already revoked");
      
        certificates[tokenId].valid = false;
    
        emit CertificateRevoked(tokenId);
    }

    function updateCertificate(uint256 tokenId, string memory newCourse) public onlyOwner {
        require(_ownerOf(tokenId) != address(0), "BCERT: token does not exist");
        require(certificates[tokenId].valid, "BCERT: certificate not valid");
        
        certificates[tokenId].course = newCourse;
       
        emit CertificateUpdated(tokenId, newCourse);
    }

  
    function getCertificatesByOwner(address owner)
        public
        view
        returns (uint256[] memory)
    {
        return ownerCertificates[owner];
    }

    function burnCertificate(uint256 tokenId) public onlyOwner {
        address owner = _ownerOf(tokenId);
        require(owner != address(0), "BCERT: token does not exist");

        delete certificates[tokenId];

        uint256[] storage certs = ownerCertificates[owner];
        for (uint256 i = 0; i < certs.length; i++) {
            if (certs[i] == tokenId) {
                certs[i] = certs[certs.length - 1];
                certs.pop();
                break;
            }
        }

        super._burn(tokenId);
    }

    function _update(address to, uint256 tokenId, address auth) internal override returns(address) {
        address from = _ownerOf(tokenId);
    
        require(
            from == address(0) || to == address(0),
            "BCERT: certificates are non-transferable"
        );

        super._update(to, tokenId, auth);
        return from;
    }
    
    function tokenURI(uint256 tokenId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (string memory)
    {
        return super.tokenURI(tokenId);
    }

    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }


}