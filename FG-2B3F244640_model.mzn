% MERIDIAN LOGISTICS -- NIGHT SHIFT ASSIGNMENT
% Instance token: FG-2B3F244640
% Self-contained MiniZinc model. Section G restores J4 eligibility on M3.
% Line priority tier is its numeric index: M1=1 (highest) ... M6=6.

int: N = 18;
int: L = 6;
set of int: JOBS = 1..N;
set of int: LINES = 1..L;

array[JOBS, LINES] of int: cost =
[| 12,  9, 11, 12,  7,  1
 | 10,  8,  9,  1, 11, 13
 | 12,  3,  8, 12, 10,  7
 |  9, 10,  1,  8, 12, 11
 |  9, 12, 12,  1,  9, 13
 | 11, 12,  1,  9,  8, 13
 | 12,  8,  8,  8,  3, 12
 | 12, 11,  7, 10,  3, 11
 | 12, 10,  8, 10,  1,  9
 | 12,  3, 11,  9, 13,  8
 | 11,  9, 10,  1, 10, 12
 | 10, 11,  1, 12, 11,  8
 |  2, 11,  1, 13, 11, 10
 | 11,  9,  9, 13, 12,  2
 |  8,  2, 11, 10,  7,  9
 |  1,  7,  8, 10, 12, 13
 |  8, 12,  1, 10,  9, 13
 |  3, 12, 11,  7, 11, 12
 |];

% Eligibility reconciled against the governing brief (Section G).
array[JOBS, LINES] of bool: eligible =
[| false, false, false, false, true,  true
 | true,  false, false, true,  false, true
 | false, true,  false, true,  false, false
 | false, false, true,  true,  true,  true
 | false, true,  true,  true,  true,  false
 | false, true,  true,  false, false, false
 | true,  true,  false, false, true,  false
 | true,  false, true,  false, true,  false
 | true,  true,  false, false, true,  true
 | true,  true,  true,  false, false, false
 | true,  false, true,  true,  true,  false
 | false, false, true,  true,  false, true
 | true,  false, true,  true,  true,  false
 | false, false, false, false, true,  true
 | true,  true,  false, false, false, false
 | true,  false, false, false, true,  false
 | false, false, true,  true,  true,  true
 | true,  false, false, true,  false, false
 |];

% x[j,m] = true iff job Jj is assigned to line Mm.
array[JOBS, LINES] of var bool: x;

constraint forall(j in JOBS)(
  sum(m in LINES)(bool2int(x[j,m])) = 1
);

constraint forall(j in JOBS, m in LINES)(
  x[j,m] -> eligible[j,m]
);

% No line may run more than four jobs.
constraint forall(m in LINES)(
  sum(j in JOBS)(bool2int(x[j,m])) <= 4
);

% M1 must run exactly three jobs.
constraint sum(j in JOBS)(bool2int(x[j,1])) = 3;

% Separation constraints.
constraint forall(m in LINES)(not (x[17,m] /\ x[5,m]));   % J17 / J5
constraint forall(m in LINES)(not (x[11,m] /\ x[14,m]));  % J11 / J14
constraint forall(m in LINES)(not (x[14,m] /\ x[7,m]));   % J14 / J7
constraint forall(m in LINES)(not (x[15,m] /\ x[8,m]));   % J15 / J8
constraint forall(m in LINES)(not (x[3,m] /\ x[5,m]));    % J3 / J5

% Strict tier precedence: first job must use a lower-numbered line.
constraint sum(m in LINES)(m * bool2int(x[13,m]))
       < sum(m in LINES)(m * bool2int(x[2,m]));   % J13 before J2
constraint sum(m in LINES)(m * bool2int(x[17,m]))
       < sum(m in LINES)(m * bool2int(x[11,m]));  % J17 before J11
constraint sum(m in LINES)(m * bool2int(x[13,m]))
       < sum(m in LINES)(m * bool2int(x[12,m]));  % J13 before J12
constraint sum(m in LINES)(m * bool2int(x[18,m]))
       < sum(m in LINES)(m * bool2int(x[2,m]));   % J18 before J2

var int: total_cost =
  sum(j in JOBS, m in LINES)(cost[j,m] * bool2int(x[j,m]));

constraint total_cost <= 31;

solve minimize total_cost;

output [
  "Instance: FG-2B3F244640\n",
  "Objective: ", show(total_cost), "\n",
  concat([ "J" ++ show(j) ++ " = M" ++
           show(sum(m in LINES)(m * bool2int(x[j,m]))) ++ "\n"
           | j in JOBS ])
];
