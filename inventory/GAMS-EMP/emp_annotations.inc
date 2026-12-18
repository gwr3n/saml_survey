$onPut
randvar demand('2') discrete 0.5 10 0.5 15
randvar demand('3') discrete 0.5 20 0.5 25

stage 1 production('1') setup('1') upperLink('1') lowerLink('1')
stage 2 production('2') setup('2') upperLink('2') lowerLink('2') inventory('1') balance('1')
stage 3 production('3') setup('3') upperLink('3') lowerLink('3') inventory('2') balance('2') demand('2')
stage 4 production('4') setup('4') upperLink('4') lowerLink('4') inventory('3') balance('3') demand('3')
stage 5 production('5') setup('5') upperLink('5') lowerLink('5') inventory('4') balance('4')
stage 6 inventory('5') balance('5') totalCost objective
$offPut
