// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/utils/Strings.sol";
import "@openzeppelin/contracts/utils/Base64.sol";

import { ECDSA } from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";

contract PulseAppNFT is ERC721
{
    uint256 private _nextTokenId ;
    mapping(string => string) private _tokenImages;
    mapping (uint256 => string) public tokenTypes;
    mapping(address => uint256) public userToken;
    mapping(string => uint256) public codeUsed;

    address public immutable signAddress;

    bytes32 private constant _PERMIT_TYPEHASH = keccak256("mint(address account,string memory code,string memory imageType,uint256 deadline)");

    constructor(address sign) ERC721("PulseApp Premium", "HEALTH")
    {
        _tokenImages["GOLD"] = "https://indigo-wasteful-bee-731.mypinata.cloud/ipfs/bafybeifzpkynxmyurhcqpsnlavff73eidaxht6nhgxburuliujrnsvwtm4/GOLD.png";
        _tokenImages["SILVER"] = "https://indigo-wasteful-bee-731.mypinata.cloud/ipfs/bafybeifzpkynxmyurhcqpsnlavff73eidaxht6nhgxburuliujrnsvwtm4/silver.png";
        _tokenImages["COPPER"] = "https://indigo-wasteful-bee-731.mypinata.cloud/ipfs/bafybeifzpkynxmyurhcqpsnlavff73eidaxht6nhgxburuliujrnsvwtm4/copper.png";
        _tokenImages["IRON"] = "https://indigo-wasteful-bee-731.mypinata.cloud/ipfs/bafybeifzpkynxmyurhcqpsnlavff73eidaxht6nhgxburuliujrnsvwtm4/iron.png";

        signAddress = sign;
        _nextTokenId = 1;
    }

    function mint(address account, string memory code, string memory imageType, uint256 deadline,bytes calldata sign) external returns (uint256)
    {
        require(block.timestamp <= deadline, "TIME OUT");
        require(account == msg.sender, "SENDER ERROR");
        require(userToken[account] == 0, "MINTED");
        require(codeUsed[code] == 0, "CODE USED");
        require(isStringEmpty(_tokenImages[imageType]) == false ,"INVALID IMAGE TYPE");

        bytes32  mHash =  keccak256(abi.encode(_PERMIT_TYPEHASH, account,  code, imageType, deadline));
        address recoverSignAddress = ECDSA.recover(mHash, sign);
        require(recoverSignAddress == signAddress, "SIGN ERROR");

        uint256 tokenId = _nextTokenId++;
        tokenTypes[tokenId] = imageType;
        codeUsed[code] = tokenId;
        userToken[account] = tokenId;

        _safeMint(account, tokenId);
        return tokenId;
    }
    function tokenURI(uint256 tokenId) public view  override(ERC721) returns (string memory)
    {
        require(ownerOf(tokenId) != address(0),"ERC721Metadata: URI query for nonexistent token");
        string memory json = Base64.encode(
            bytes(
                string.concat(
                    '{"name":"PulseApp Premium # ',Strings.toString(tokenId),'",',
                    '"description":"The PulseApp SBT represents every real subscriber and gives early participants meaningful advantages.",',
                    '"image":"',_tokenImages[tokenTypes[tokenId]],'",',
                    '"external_link": "https://www.pulseapp.tech/",',
                    '"attributes":[{"trait_type":"Type","value":"',tokenTypes[tokenId],'"}]',
                    '}'
                )
            )
        );
        // Return encoded data URI
        return string.concat("data:application/json;base64,", json);
    }

    function _update(address to, uint256 tokenId, address auth) internal override returns (address)  
    {
        address previousOwner = super._update(to, tokenId, auth);

        if (previousOwner != address(0)) 
        {
            revert ERC721InvalidOperator(msg.sender);
        }
        return previousOwner;
    }
    function isStringEmpty(string memory input) private pure returns (bool) {
        return bytes(input).length == 0;
    }

    function getMintCount() external view returns (uint256)
    {
        return _nextTokenId -1;
    }
}