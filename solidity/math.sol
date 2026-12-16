// SPDX-License-Identifier: MIT
pragma solidity ^0.9.0;

library MathLib{

    function gcd(uint256 a,uint256 b) internal pure returns(uint256){
        while(b != 0){
            uint256 temp = b;
            b = a % b;
            a = temp;
        }
        return a;
    }

    function sqrt(uint256 x) internal pure returns(uint256){
        if (x==0) return 0;
        if (x==1) return 1;
        uint256 z = x;
        uint256 y = (x+1)/2;
        while(y<z){
            z=y;
            y=(x/y+y)/2;
        }
        return z;
    }
}

contract TestMath{
    using MathLib for uint256;
    function testGcd(uint a,uint b) external pure returns(uint){
        return MathLib.gcd(a, b);
    }
    function testSqrt(uint x) external pure returns(uint){
        return MathLib.sqrt(x);
    }
}