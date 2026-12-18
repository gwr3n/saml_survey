NAME        
ROWS
 N  Obj     
 L  ub_0    
 L  ub_1    
 L  ub_2    
 L  ub_3    
 L  ub_4    
 L  ub_5    
 L  ub_6    
 L  ub_7    
 L  ub_8    
 L  ub_9    
 E  eq_0    
 E  eq_1    
 E  eq_2    
 E  eq_3    
 E  eq_4    
COLUMNS
    MARK0000  'MARKER'                 'INTORG'
    production_1  Obj       4
    production_1  ub_0      1
    production_1  ub_5      -1
    production_1  eq_0      -1
    production_2  Obj       4.2000000000000002
    production_2  ub_1      1
    production_2  ub_6      -1
    production_2  eq_1      -1
    production_3  Obj       3.7999999999999998
    production_3  ub_2      1
    production_3  ub_7      -1
    production_3  eq_2      -1
    production_4  Obj       4.0999999999999996
    production_4  ub_3      1
    production_4  ub_8      -1
    production_4  eq_3      -1
    production_5  Obj       3.8999999999999999
    production_5  ub_4      1
    production_5  ub_9      -1
    production_5  eq_4      -1
    inventory_1  Obj       0.5
    inventory_1  eq_0      1
    inventory_1  eq_1      -1
    inventory_2  Obj       0.59999999999999998
    inventory_2  eq_1      1
    inventory_2  eq_2      -1
    inventory_3  Obj       0.40000000000000002
    inventory_3  eq_2      1
    inventory_3  eq_3      -1
    inventory_4  Obj       0.69999999999999996
    inventory_4  eq_3      1
    inventory_4  eq_4      -1
    inventory_5  Obj       0.5
    inventory_5  eq_4      1
    setup_1   Obj       100
    setup_1   ub_0      -90
    setup_1   ub_5      1
    setup_2   Obj       90
    setup_2   ub_1      -70
    setup_2   ub_6      1
    setup_3   Obj       110
    setup_3   ub_2      -55
    setup_3   ub_7      1
    setup_4   Obj       80
    setup_4   ub_3      -30
    setup_4   ub_8      1
    setup_5   Obj       95
    setup_5   ub_4      -20
    setup_5   ub_9      1
    MARK0001  'MARKER'                 'INTEND'
RHS
    RHS_V     eq_0      -20
    RHS_V     eq_1      -15
    RHS_V     eq_2      -25
    RHS_V     eq_3      -10
    RHS_V     eq_4      -20
BOUNDS
 LI BOUND     production_1  0
 LI BOUND     production_2  0
 LI BOUND     production_3  0
 LI BOUND     production_4  0
 LI BOUND     production_5  0
 LI BOUND     inventory_1  0
 LI BOUND     inventory_2  0
 LI BOUND     inventory_3  0
 LI BOUND     inventory_4  0
 LI BOUND     inventory_5  0
 BV BOUND     setup_1 
 BV BOUND     setup_2 
 BV BOUND     setup_3 
 BV BOUND     setup_4 
 BV BOUND     setup_5 
ENDATA
