/*************************************************************************************
 *
 * Bearing container.
 *
 *************************************************************************************
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED,
 * INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A
 * PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHOR OR COPYRIGHT
 * HOLDER BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION
 * OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE
 * SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
 *
 * IT IS NOT PERMITTED TO MODIFY THIS COMMENT BLOCK.
 *
 * (c)2022, Claude "Tryphon" Theroux, Montreal, Quebec, Canada
 * http://www.ctheroux.com/
 *
 ************************************************************************************/

// Set it to lid, body or both.
Generate = "both";  // [both, body, lid]

// Bearing model
// NOTE To add a new bearing model, simply add a sub-array to the bearingDefinitions array.
BearingModel = "693ZZ"; // [605ZZ,608ZZ,623ZZ,624VV,625ZZ,6700ZZ,693ZZ,695ZZ,F688ZZ,FZ0463,LM8UU,MR105ZZ]

// Bearing count
BearingCount = 12;

// Lid tolerance in mm 
LidClearance = 0.03;

// Container tolerance in mm
ContainerTolerance = 1;

// Wall tickness in mm
WallTickness = 0.6;

// Air vent hole diameter in mm
AirVentHoleDiameter = 1.5;

// Distance between lid and body in mm
BodyLidDistance = 10;

////////////////////////////////////////////////////////////////
// 
// Computed values. Nothing should be modified below this line.
//

$fn = 60;

// Bearing definitions: [ bearing model, outer diameter in mm, tickness in mm]
bearingDefinitions = [
                [ "605ZZ", 14, 5 ],
                [ "608ZZ", 22, 7 ],
                [ "623ZZ", 10, 4 ],
                [ "624VV", 13, 6 ],
                [ "625ZZ", 16, 5 ],
                [ "6700ZZ", 15, 4 ],
                [ "693ZZ", 8, 3 ],
                [ "695ZZ", 13, 4 ],
                [ "F688ZZ", 18, 5 ],
                [ "FZ0463", 13, 4 ],
                [ "LM8UU", 15, 24 ],
                [ "MR105ZZ", 10, 4 ],
           ];
           
function getBearing(pBearingArray, pName, pIndex = 0) = ( pIndex > len(pBearingArray) - 1 ? undef : ( pBearingArray[pIndex][0] == pName ? pBearingArray[pIndex] : getBearing(pBearingArray, pName, pIndex + 1)) );       

bearingDefinition = getBearing(bearingDefinitions, BearingModel);

if( is_undef(bearingDefinition) ) {
    assert(false, str("ERROR: Undefined bearing ", BearingModel));
}

module GenerateBody(pBearingDefinition) {
    difference() {
        cylinder(h = BearingCount * pBearingDefinition[2] + WallTickness + ContainerTolerance, d = pBearingDefinition[1] + 2 * WallTickness + ContainerTolerance);
        translate([0, 0, WallTickness]) cylinder(h = BearingCount * pBearingDefinition[2] + ContainerTolerance, d = pBearingDefinition[1] + ContainerTolerance);
        //cylinder(h = WallTickness, d = AirVentHoleDiameter);
    }
}

module GenerateLid(pBearingDefinition) {
    difference() {
        cylinder(h = pBearingDefinition[2] * 2 + WallTickness, d = pBearingDefinition[1] + 4 * WallTickness + ContainerTolerance);
        translate([0, 0, WallTickness]) cylinder(h = pBearingDefinition[2] * 2, d = pBearingDefinition[1] + 2 * WallTickness + ContainerTolerance + LidClearance);
        cylinder(h = WallTickness, d = AirVentHoleDiameter);
    }
}


if( Generate == "body" ) {
    GenerateBody(bearingDefinition);
} else if ( Generate == "lid" ) {
    GenerateLid(bearingDefinition);
} else if ( Generate == "both" ) {
    GenerateBody(bearingDefinition);
    translate([ bearingDefinition[1] + BodyLidDistance, 0, 0]) GenerateLid(bearingDefinition);
} else {
    assert(false, str("ERROR: Invalid Generate value ", Generate));
}