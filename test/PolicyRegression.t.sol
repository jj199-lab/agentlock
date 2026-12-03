// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
/// @dev Synthetic pure authorization predicates only. Never deployed.
contract PolicyRegressionTest {
 function intended(uint8 b,uint8 a,uint8 flags) internal pure returns(bool){return flags==15&&a>0&&a<=b&&a<=40;}
 function defective(uint8 b,uint8 a,uint8 flags) internal pure returns(bool){return (flags&11)==11&&a>0&&a<=b&&a<=40;}
 function testRecipientOmissionWitness() public pure {require(!intended(1,1,11),"reference must deny");require(defective(1,1,11),"fixture must allow");}
 function testRecipientOmissionDomain() public pure {uint256 count;for(uint256 b=0;b<256;b++){for(uint256 a=1;a<=40&&a<=b;a++){if(defective(uint8(b),uint8(a),11)&&!intended(uint8(b),uint8(a),11))count++;}}require(count==9420,"unexpected authorization count");}
}
