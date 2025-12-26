
;CodeVisionAVR C Compiler V3.14 Advanced
;(C) Copyright 1998-2014 Pavel Haiduc, HP InfoTech s.r.l.
;http://www.hpinfotech.com

;Build configuration    : Debug
;Chip type              : ATmega32
;Program type           : Application
;Clock frequency        : 8.000000 MHz
;Memory model           : Small
;Optimize for           : Size
;(s)printf features     : int, width
;(s)scanf features      : int, width
;External RAM size      : 0
;Data Stack size        : 512 byte(s)
;Heap size              : 0 byte(s)
;Promote 'char' to 'int': Yes
;'char' is unsigned     : Yes
;8 bit enums            : Yes
;Global 'const' stored in FLASH: No
;Enhanced function parameter passing: Yes
;Enhanced core instructions: On
;Automatic register allocation for global variables: On
;Smart register allocation: On

	#define _MODEL_SMALL_

	#pragma AVRPART ADMIN PART_NAME ATmega32
	#pragma AVRPART MEMORY PROG_FLASH 32768
	#pragma AVRPART MEMORY EEPROM 1024
	#pragma AVRPART MEMORY INT_SRAM SIZE 2048
	#pragma AVRPART MEMORY INT_SRAM START_ADDR 0x60

	#define CALL_SUPPORTED 1

	.LISTMAC
	.EQU UDRE=0x5
	.EQU RXC=0x7
	.EQU USR=0xB
	.EQU UDR=0xC
	.EQU SPSR=0xE
	.EQU SPDR=0xF
	.EQU EERE=0x0
	.EQU EEWE=0x1
	.EQU EEMWE=0x2
	.EQU EECR=0x1C
	.EQU EEDR=0x1D
	.EQU EEARL=0x1E
	.EQU EEARH=0x1F
	.EQU WDTCR=0x21
	.EQU MCUCR=0x35
	.EQU GICR=0x3B
	.EQU SPL=0x3D
	.EQU SPH=0x3E
	.EQU SREG=0x3F

	.DEF R0X0=R0
	.DEF R0X1=R1
	.DEF R0X2=R2
	.DEF R0X3=R3
	.DEF R0X4=R4
	.DEF R0X5=R5
	.DEF R0X6=R6
	.DEF R0X7=R7
	.DEF R0X8=R8
	.DEF R0X9=R9
	.DEF R0XA=R10
	.DEF R0XB=R11
	.DEF R0XC=R12
	.DEF R0XD=R13
	.DEF R0XE=R14
	.DEF R0XF=R15
	.DEF R0X10=R16
	.DEF R0X11=R17
	.DEF R0X12=R18
	.DEF R0X13=R19
	.DEF R0X14=R20
	.DEF R0X15=R21
	.DEF R0X16=R22
	.DEF R0X17=R23
	.DEF R0X18=R24
	.DEF R0X19=R25
	.DEF R0X1A=R26
	.DEF R0X1B=R27
	.DEF R0X1C=R28
	.DEF R0X1D=R29
	.DEF R0X1E=R30
	.DEF R0X1F=R31

	.EQU __SRAM_START=0x0060
	.EQU __SRAM_END=0x085F
	.EQU __DSTACK_SIZE=0x0200
	.EQU __HEAP_SIZE=0x0000
	.EQU __CLEAR_SRAM_SIZE=__SRAM_END-__SRAM_START+1

	.MACRO __CPD1N
	CPI  R30,LOW(@0)
	LDI  R26,HIGH(@0)
	CPC  R31,R26
	LDI  R26,BYTE3(@0)
	CPC  R22,R26
	LDI  R26,BYTE4(@0)
	CPC  R23,R26
	.ENDM

	.MACRO __CPD2N
	CPI  R26,LOW(@0)
	LDI  R30,HIGH(@0)
	CPC  R27,R30
	LDI  R30,BYTE3(@0)
	CPC  R24,R30
	LDI  R30,BYTE4(@0)
	CPC  R25,R30
	.ENDM

	.MACRO __CPWRR
	CP   R@0,R@2
	CPC  R@1,R@3
	.ENDM

	.MACRO __CPWRN
	CPI  R@0,LOW(@2)
	LDI  R30,HIGH(@2)
	CPC  R@1,R30
	.ENDM

	.MACRO __ADDB1MN
	SUBI R30,LOW(-@0-(@1))
	.ENDM

	.MACRO __ADDB2MN
	SUBI R26,LOW(-@0-(@1))
	.ENDM

	.MACRO __ADDW1MN
	SUBI R30,LOW(-@0-(@1))
	SBCI R31,HIGH(-@0-(@1))
	.ENDM

	.MACRO __ADDW2MN
	SUBI R26,LOW(-@0-(@1))
	SBCI R27,HIGH(-@0-(@1))
	.ENDM

	.MACRO __ADDW1FN
	SUBI R30,LOW(-2*@0-(@1))
	SBCI R31,HIGH(-2*@0-(@1))
	.ENDM

	.MACRO __ADDD1FN
	SUBI R30,LOW(-2*@0-(@1))
	SBCI R31,HIGH(-2*@0-(@1))
	SBCI R22,BYTE3(-2*@0-(@1))
	.ENDM

	.MACRO __ADDD1N
	SUBI R30,LOW(-@0)
	SBCI R31,HIGH(-@0)
	SBCI R22,BYTE3(-@0)
	SBCI R23,BYTE4(-@0)
	.ENDM

	.MACRO __ADDD2N
	SUBI R26,LOW(-@0)
	SBCI R27,HIGH(-@0)
	SBCI R24,BYTE3(-@0)
	SBCI R25,BYTE4(-@0)
	.ENDM

	.MACRO __SUBD1N
	SUBI R30,LOW(@0)
	SBCI R31,HIGH(@0)
	SBCI R22,BYTE3(@0)
	SBCI R23,BYTE4(@0)
	.ENDM

	.MACRO __SUBD2N
	SUBI R26,LOW(@0)
	SBCI R27,HIGH(@0)
	SBCI R24,BYTE3(@0)
	SBCI R25,BYTE4(@0)
	.ENDM

	.MACRO __ANDBMNN
	LDS  R30,@0+(@1)
	ANDI R30,LOW(@2)
	STS  @0+(@1),R30
	.ENDM

	.MACRO __ANDWMNN
	LDS  R30,@0+(@1)
	ANDI R30,LOW(@2)
	STS  @0+(@1),R30
	LDS  R30,@0+(@1)+1
	ANDI R30,HIGH(@2)
	STS  @0+(@1)+1,R30
	.ENDM

	.MACRO __ANDD1N
	ANDI R30,LOW(@0)
	ANDI R31,HIGH(@0)
	ANDI R22,BYTE3(@0)
	ANDI R23,BYTE4(@0)
	.ENDM

	.MACRO __ANDD2N
	ANDI R26,LOW(@0)
	ANDI R27,HIGH(@0)
	ANDI R24,BYTE3(@0)
	ANDI R25,BYTE4(@0)
	.ENDM

	.MACRO __ORBMNN
	LDS  R30,@0+(@1)
	ORI  R30,LOW(@2)
	STS  @0+(@1),R30
	.ENDM

	.MACRO __ORWMNN
	LDS  R30,@0+(@1)
	ORI  R30,LOW(@2)
	STS  @0+(@1),R30
	LDS  R30,@0+(@1)+1
	ORI  R30,HIGH(@2)
	STS  @0+(@1)+1,R30
	.ENDM

	.MACRO __ORD1N
	ORI  R30,LOW(@0)
	ORI  R31,HIGH(@0)
	ORI  R22,BYTE3(@0)
	ORI  R23,BYTE4(@0)
	.ENDM

	.MACRO __ORD2N
	ORI  R26,LOW(@0)
	ORI  R27,HIGH(@0)
	ORI  R24,BYTE3(@0)
	ORI  R25,BYTE4(@0)
	.ENDM

	.MACRO __DELAY_USB
	LDI  R24,LOW(@0)
__DELAY_USB_LOOP:
	DEC  R24
	BRNE __DELAY_USB_LOOP
	.ENDM

	.MACRO __DELAY_USW
	LDI  R24,LOW(@0)
	LDI  R25,HIGH(@0)
__DELAY_USW_LOOP:
	SBIW R24,1
	BRNE __DELAY_USW_LOOP
	.ENDM

	.MACRO __GETD1S
	LDD  R30,Y+@0
	LDD  R31,Y+@0+1
	LDD  R22,Y+@0+2
	LDD  R23,Y+@0+3
	.ENDM

	.MACRO __GETD2S
	LDD  R26,Y+@0
	LDD  R27,Y+@0+1
	LDD  R24,Y+@0+2
	LDD  R25,Y+@0+3
	.ENDM

	.MACRO __PUTD1S
	STD  Y+@0,R30
	STD  Y+@0+1,R31
	STD  Y+@0+2,R22
	STD  Y+@0+3,R23
	.ENDM

	.MACRO __PUTD2S
	STD  Y+@0,R26
	STD  Y+@0+1,R27
	STD  Y+@0+2,R24
	STD  Y+@0+3,R25
	.ENDM

	.MACRO __PUTDZ2
	STD  Z+@0,R26
	STD  Z+@0+1,R27
	STD  Z+@0+2,R24
	STD  Z+@0+3,R25
	.ENDM

	.MACRO __CLRD1S
	STD  Y+@0,R30
	STD  Y+@0+1,R30
	STD  Y+@0+2,R30
	STD  Y+@0+3,R30
	.ENDM

	.MACRO __POINTB1MN
	LDI  R30,LOW(@0+(@1))
	.ENDM

	.MACRO __POINTW1MN
	LDI  R30,LOW(@0+(@1))
	LDI  R31,HIGH(@0+(@1))
	.ENDM

	.MACRO __POINTD1M
	LDI  R30,LOW(@0)
	LDI  R31,HIGH(@0)
	LDI  R22,BYTE3(@0)
	LDI  R23,BYTE4(@0)
	.ENDM

	.MACRO __POINTW1FN
	LDI  R30,LOW(2*@0+(@1))
	LDI  R31,HIGH(2*@0+(@1))
	.ENDM

	.MACRO __POINTD1FN
	LDI  R30,LOW(2*@0+(@1))
	LDI  R31,HIGH(2*@0+(@1))
	LDI  R22,BYTE3(2*@0+(@1))
	LDI  R23,BYTE4(2*@0+(@1))
	.ENDM

	.MACRO __POINTB2MN
	LDI  R26,LOW(@0+(@1))
	.ENDM

	.MACRO __POINTW2MN
	LDI  R26,LOW(@0+(@1))
	LDI  R27,HIGH(@0+(@1))
	.ENDM

	.MACRO __POINTW2FN
	LDI  R26,LOW(2*@0+(@1))
	LDI  R27,HIGH(2*@0+(@1))
	.ENDM

	.MACRO __POINTD2FN
	LDI  R26,LOW(2*@0+(@1))
	LDI  R27,HIGH(2*@0+(@1))
	LDI  R24,BYTE3(2*@0+(@1))
	LDI  R25,BYTE4(2*@0+(@1))
	.ENDM

	.MACRO __POINTBRM
	LDI  R@0,LOW(@1)
	.ENDM

	.MACRO __POINTWRM
	LDI  R@0,LOW(@2)
	LDI  R@1,HIGH(@2)
	.ENDM

	.MACRO __POINTBRMN
	LDI  R@0,LOW(@1+(@2))
	.ENDM

	.MACRO __POINTWRMN
	LDI  R@0,LOW(@2+(@3))
	LDI  R@1,HIGH(@2+(@3))
	.ENDM

	.MACRO __POINTWRFN
	LDI  R@0,LOW(@2*2+(@3))
	LDI  R@1,HIGH(@2*2+(@3))
	.ENDM

	.MACRO __GETD1N
	LDI  R30,LOW(@0)
	LDI  R31,HIGH(@0)
	LDI  R22,BYTE3(@0)
	LDI  R23,BYTE4(@0)
	.ENDM

	.MACRO __GETD2N
	LDI  R26,LOW(@0)
	LDI  R27,HIGH(@0)
	LDI  R24,BYTE3(@0)
	LDI  R25,BYTE4(@0)
	.ENDM

	.MACRO __GETB1MN
	LDS  R30,@0+(@1)
	.ENDM

	.MACRO __GETB1HMN
	LDS  R31,@0+(@1)
	.ENDM

	.MACRO __GETW1MN
	LDS  R30,@0+(@1)
	LDS  R31,@0+(@1)+1
	.ENDM

	.MACRO __GETD1MN
	LDS  R30,@0+(@1)
	LDS  R31,@0+(@1)+1
	LDS  R22,@0+(@1)+2
	LDS  R23,@0+(@1)+3
	.ENDM

	.MACRO __GETBRMN
	LDS  R@0,@1+(@2)
	.ENDM

	.MACRO __GETWRMN
	LDS  R@0,@2+(@3)
	LDS  R@1,@2+(@3)+1
	.ENDM

	.MACRO __GETWRZ
	LDD  R@0,Z+@2
	LDD  R@1,Z+@2+1
	.ENDM

	.MACRO __GETD2Z
	LDD  R26,Z+@0
	LDD  R27,Z+@0+1
	LDD  R24,Z+@0+2
	LDD  R25,Z+@0+3
	.ENDM

	.MACRO __GETB2MN
	LDS  R26,@0+(@1)
	.ENDM

	.MACRO __GETW2MN
	LDS  R26,@0+(@1)
	LDS  R27,@0+(@1)+1
	.ENDM

	.MACRO __GETD2MN
	LDS  R26,@0+(@1)
	LDS  R27,@0+(@1)+1
	LDS  R24,@0+(@1)+2
	LDS  R25,@0+(@1)+3
	.ENDM

	.MACRO __PUTB1MN
	STS  @0+(@1),R30
	.ENDM

	.MACRO __PUTW1MN
	STS  @0+(@1),R30
	STS  @0+(@1)+1,R31
	.ENDM

	.MACRO __PUTD1MN
	STS  @0+(@1),R30
	STS  @0+(@1)+1,R31
	STS  @0+(@1)+2,R22
	STS  @0+(@1)+3,R23
	.ENDM

	.MACRO __PUTB1EN
	LDI  R26,LOW(@0+(@1))
	LDI  R27,HIGH(@0+(@1))
	CALL __EEPROMWRB
	.ENDM

	.MACRO __PUTW1EN
	LDI  R26,LOW(@0+(@1))
	LDI  R27,HIGH(@0+(@1))
	CALL __EEPROMWRW
	.ENDM

	.MACRO __PUTD1EN
	LDI  R26,LOW(@0+(@1))
	LDI  R27,HIGH(@0+(@1))
	CALL __EEPROMWRD
	.ENDM

	.MACRO __PUTBR0MN
	STS  @0+(@1),R0
	.ENDM

	.MACRO __PUTBMRN
	STS  @0+(@1),R@2
	.ENDM

	.MACRO __PUTWMRN
	STS  @0+(@1),R@2
	STS  @0+(@1)+1,R@3
	.ENDM

	.MACRO __PUTBZR
	STD  Z+@1,R@0
	.ENDM

	.MACRO __PUTWZR
	STD  Z+@2,R@0
	STD  Z+@2+1,R@1
	.ENDM

	.MACRO __GETW1R
	MOV  R30,R@0
	MOV  R31,R@1
	.ENDM

	.MACRO __GETW2R
	MOV  R26,R@0
	MOV  R27,R@1
	.ENDM

	.MACRO __GETWRN
	LDI  R@0,LOW(@2)
	LDI  R@1,HIGH(@2)
	.ENDM

	.MACRO __PUTW1R
	MOV  R@0,R30
	MOV  R@1,R31
	.ENDM

	.MACRO __PUTW2R
	MOV  R@0,R26
	MOV  R@1,R27
	.ENDM

	.MACRO __ADDWRN
	SUBI R@0,LOW(-@2)
	SBCI R@1,HIGH(-@2)
	.ENDM

	.MACRO __ADDWRR
	ADD  R@0,R@2
	ADC  R@1,R@3
	.ENDM

	.MACRO __SUBWRN
	SUBI R@0,LOW(@2)
	SBCI R@1,HIGH(@2)
	.ENDM

	.MACRO __SUBWRR
	SUB  R@0,R@2
	SBC  R@1,R@3
	.ENDM

	.MACRO __ANDWRN
	ANDI R@0,LOW(@2)
	ANDI R@1,HIGH(@2)
	.ENDM

	.MACRO __ANDWRR
	AND  R@0,R@2
	AND  R@1,R@3
	.ENDM

	.MACRO __ORWRN
	ORI  R@0,LOW(@2)
	ORI  R@1,HIGH(@2)
	.ENDM

	.MACRO __ORWRR
	OR   R@0,R@2
	OR   R@1,R@3
	.ENDM

	.MACRO __EORWRR
	EOR  R@0,R@2
	EOR  R@1,R@3
	.ENDM

	.MACRO __GETWRS
	LDD  R@0,Y+@2
	LDD  R@1,Y+@2+1
	.ENDM

	.MACRO __PUTBSR
	STD  Y+@1,R@0
	.ENDM

	.MACRO __PUTWSR
	STD  Y+@2,R@0
	STD  Y+@2+1,R@1
	.ENDM

	.MACRO __MOVEWRR
	MOV  R@0,R@2
	MOV  R@1,R@3
	.ENDM

	.MACRO __INWR
	IN   R@0,@2
	IN   R@1,@2+1
	.ENDM

	.MACRO __OUTWR
	OUT  @2+1,R@1
	OUT  @2,R@0
	.ENDM

	.MACRO __CALL1MN
	LDS  R30,@0+(@1)
	LDS  R31,@0+(@1)+1
	ICALL
	.ENDM

	.MACRO __CALL1FN
	LDI  R30,LOW(2*@0+(@1))
	LDI  R31,HIGH(2*@0+(@1))
	CALL __GETW1PF
	ICALL
	.ENDM

	.MACRO __CALL2EN
	PUSH R26
	PUSH R27
	LDI  R26,LOW(@0+(@1))
	LDI  R27,HIGH(@0+(@1))
	CALL __EEPROMRDW
	POP  R27
	POP  R26
	ICALL
	.ENDM

	.MACRO __CALL2EX
	SUBI R26,LOW(-@0)
	SBCI R27,HIGH(-@0)
	CALL __EEPROMRDD
	ICALL
	.ENDM

	.MACRO __GETW1STACK
	IN   R30,SPL
	IN   R31,SPH
	ADIW R30,@0+1
	LD   R0,Z+
	LD   R31,Z
	MOV  R30,R0
	.ENDM

	.MACRO __GETD1STACK
	IN   R30,SPL
	IN   R31,SPH
	ADIW R30,@0+1
	LD   R0,Z+
	LD   R1,Z+
	LD   R22,Z
	MOVW R30,R0
	.ENDM

	.MACRO __NBST
	BST  R@0,@1
	IN   R30,SREG
	LDI  R31,0x40
	EOR  R30,R31
	OUT  SREG,R30
	.ENDM


	.MACRO __PUTB1SN
	LDD  R26,Y+@0
	LDD  R27,Y+@0+1
	SUBI R26,LOW(-@1)
	SBCI R27,HIGH(-@1)
	ST   X,R30
	.ENDM

	.MACRO __PUTW1SN
	LDD  R26,Y+@0
	LDD  R27,Y+@0+1
	SUBI R26,LOW(-@1)
	SBCI R27,HIGH(-@1)
	ST   X+,R30
	ST   X,R31
	.ENDM

	.MACRO __PUTD1SN
	LDD  R26,Y+@0
	LDD  R27,Y+@0+1
	SUBI R26,LOW(-@1)
	SBCI R27,HIGH(-@1)
	CALL __PUTDP1
	.ENDM

	.MACRO __PUTB1SNS
	LDD  R26,Y+@0
	LDD  R27,Y+@0+1
	ADIW R26,@1
	ST   X,R30
	.ENDM

	.MACRO __PUTW1SNS
	LDD  R26,Y+@0
	LDD  R27,Y+@0+1
	ADIW R26,@1
	ST   X+,R30
	ST   X,R31
	.ENDM

	.MACRO __PUTD1SNS
	LDD  R26,Y+@0
	LDD  R27,Y+@0+1
	ADIW R26,@1
	CALL __PUTDP1
	.ENDM

	.MACRO __PUTB1PMN
	LDS  R26,@0
	LDS  R27,@0+1
	SUBI R26,LOW(-@1)
	SBCI R27,HIGH(-@1)
	ST   X,R30
	.ENDM

	.MACRO __PUTW1PMN
	LDS  R26,@0
	LDS  R27,@0+1
	SUBI R26,LOW(-@1)
	SBCI R27,HIGH(-@1)
	ST   X+,R30
	ST   X,R31
	.ENDM

	.MACRO __PUTD1PMN
	LDS  R26,@0
	LDS  R27,@0+1
	SUBI R26,LOW(-@1)
	SBCI R27,HIGH(-@1)
	CALL __PUTDP1
	.ENDM

	.MACRO __PUTB1PMNS
	LDS  R26,@0
	LDS  R27,@0+1
	ADIW R26,@1
	ST   X,R30
	.ENDM

	.MACRO __PUTW1PMNS
	LDS  R26,@0
	LDS  R27,@0+1
	ADIW R26,@1
	ST   X+,R30
	ST   X,R31
	.ENDM

	.MACRO __PUTD1PMNS
	LDS  R26,@0
	LDS  R27,@0+1
	ADIW R26,@1
	CALL __PUTDP1
	.ENDM

	.MACRO __PUTB1RN
	MOVW R26,R@0
	SUBI R26,LOW(-@1)
	SBCI R27,HIGH(-@1)
	ST   X,R30
	.ENDM

	.MACRO __PUTW1RN
	MOVW R26,R@0
	SUBI R26,LOW(-@1)
	SBCI R27,HIGH(-@1)
	ST   X+,R30
	ST   X,R31
	.ENDM

	.MACRO __PUTD1RN
	MOVW R26,R@0
	SUBI R26,LOW(-@1)
	SBCI R27,HIGH(-@1)
	CALL __PUTDP1
	.ENDM

	.MACRO __PUTB1RNS
	MOVW R26,R@0
	ADIW R26,@1
	ST   X,R30
	.ENDM

	.MACRO __PUTW1RNS
	MOVW R26,R@0
	ADIW R26,@1
	ST   X+,R30
	ST   X,R31
	.ENDM

	.MACRO __PUTD1RNS
	MOVW R26,R@0
	ADIW R26,@1
	CALL __PUTDP1
	.ENDM

	.MACRO __PUTB1RON
	MOV  R26,R@0
	MOV  R27,R@1
	SUBI R26,LOW(-@2)
	SBCI R27,HIGH(-@2)
	ST   X,R30
	.ENDM

	.MACRO __PUTW1RON
	MOV  R26,R@0
	MOV  R27,R@1
	SUBI R26,LOW(-@2)
	SBCI R27,HIGH(-@2)
	ST   X+,R30
	ST   X,R31
	.ENDM

	.MACRO __PUTD1RON
	MOV  R26,R@0
	MOV  R27,R@1
	SUBI R26,LOW(-@2)
	SBCI R27,HIGH(-@2)
	CALL __PUTDP1
	.ENDM

	.MACRO __PUTB1RONS
	MOV  R26,R@0
	MOV  R27,R@1
	ADIW R26,@2
	ST   X,R30
	.ENDM

	.MACRO __PUTW1RONS
	MOV  R26,R@0
	MOV  R27,R@1
	ADIW R26,@2
	ST   X+,R30
	ST   X,R31
	.ENDM

	.MACRO __PUTD1RONS
	MOV  R26,R@0
	MOV  R27,R@1
	ADIW R26,@2
	CALL __PUTDP1
	.ENDM


	.MACRO __GETB1SX
	MOVW R30,R28
	SUBI R30,LOW(-@0)
	SBCI R31,HIGH(-@0)
	LD   R30,Z
	.ENDM

	.MACRO __GETB1HSX
	MOVW R30,R28
	SUBI R30,LOW(-@0)
	SBCI R31,HIGH(-@0)
	LD   R31,Z
	.ENDM

	.MACRO __GETW1SX
	MOVW R30,R28
	SUBI R30,LOW(-@0)
	SBCI R31,HIGH(-@0)
	LD   R0,Z+
	LD   R31,Z
	MOV  R30,R0
	.ENDM

	.MACRO __GETD1SX
	MOVW R30,R28
	SUBI R30,LOW(-@0)
	SBCI R31,HIGH(-@0)
	LD   R0,Z+
	LD   R1,Z+
	LD   R22,Z+
	LD   R23,Z
	MOVW R30,R0
	.ENDM

	.MACRO __GETB2SX
	MOVW R26,R28
	SUBI R26,LOW(-@0)
	SBCI R27,HIGH(-@0)
	LD   R26,X
	.ENDM

	.MACRO __GETW2SX
	MOVW R26,R28
	SUBI R26,LOW(-@0)
	SBCI R27,HIGH(-@0)
	LD   R0,X+
	LD   R27,X
	MOV  R26,R0
	.ENDM

	.MACRO __GETD2SX
	MOVW R26,R28
	SUBI R26,LOW(-@0)
	SBCI R27,HIGH(-@0)
	LD   R0,X+
	LD   R1,X+
	LD   R24,X+
	LD   R25,X
	MOVW R26,R0
	.ENDM

	.MACRO __GETBRSX
	MOVW R30,R28
	SUBI R30,LOW(-@1)
	SBCI R31,HIGH(-@1)
	LD   R@0,Z
	.ENDM

	.MACRO __GETWRSX
	MOVW R30,R28
	SUBI R30,LOW(-@2)
	SBCI R31,HIGH(-@2)
	LD   R@0,Z+
	LD   R@1,Z
	.ENDM

	.MACRO __GETBRSX2
	MOVW R26,R28
	SUBI R26,LOW(-@1)
	SBCI R27,HIGH(-@1)
	LD   R@0,X
	.ENDM

	.MACRO __GETWRSX2
	MOVW R26,R28
	SUBI R26,LOW(-@2)
	SBCI R27,HIGH(-@2)
	LD   R@0,X+
	LD   R@1,X
	.ENDM

	.MACRO __LSLW8SX
	MOVW R30,R28
	SUBI R30,LOW(-@0)
	SBCI R31,HIGH(-@0)
	LD   R31,Z
	CLR  R30
	.ENDM

	.MACRO __PUTB1SX
	MOVW R26,R28
	SUBI R26,LOW(-@0)
	SBCI R27,HIGH(-@0)
	ST   X,R30
	.ENDM

	.MACRO __PUTW1SX
	MOVW R26,R28
	SUBI R26,LOW(-@0)
	SBCI R27,HIGH(-@0)
	ST   X+,R30
	ST   X,R31
	.ENDM

	.MACRO __PUTD1SX
	MOVW R26,R28
	SUBI R26,LOW(-@0)
	SBCI R27,HIGH(-@0)
	ST   X+,R30
	ST   X+,R31
	ST   X+,R22
	ST   X,R23
	.ENDM

	.MACRO __CLRW1SX
	MOVW R26,R28
	SUBI R26,LOW(-@0)
	SBCI R27,HIGH(-@0)
	ST   X+,R30
	ST   X,R30
	.ENDM

	.MACRO __CLRD1SX
	MOVW R26,R28
	SUBI R26,LOW(-@0)
	SBCI R27,HIGH(-@0)
	ST   X+,R30
	ST   X+,R30
	ST   X+,R30
	ST   X,R30
	.ENDM

	.MACRO __PUTB2SX
	MOVW R30,R28
	SUBI R30,LOW(-@0)
	SBCI R31,HIGH(-@0)
	ST   Z,R26
	.ENDM

	.MACRO __PUTW2SX
	MOVW R30,R28
	SUBI R30,LOW(-@0)
	SBCI R31,HIGH(-@0)
	ST   Z+,R26
	ST   Z,R27
	.ENDM

	.MACRO __PUTD2SX
	MOVW R30,R28
	SUBI R30,LOW(-@0)
	SBCI R31,HIGH(-@0)
	ST   Z+,R26
	ST   Z+,R27
	ST   Z+,R24
	ST   Z,R25
	.ENDM

	.MACRO __PUTBSRX
	MOVW R30,R28
	SUBI R30,LOW(-@1)
	SBCI R31,HIGH(-@1)
	ST   Z,R@0
	.ENDM

	.MACRO __PUTWSRX
	MOVW R30,R28
	SUBI R30,LOW(-@2)
	SBCI R31,HIGH(-@2)
	ST   Z+,R@0
	ST   Z,R@1
	.ENDM

	.MACRO __PUTB1SNX
	MOVW R26,R28
	SUBI R26,LOW(-@0)
	SBCI R27,HIGH(-@0)
	LD   R0,X+
	LD   R27,X
	MOV  R26,R0
	SUBI R26,LOW(-@1)
	SBCI R27,HIGH(-@1)
	ST   X,R30
	.ENDM

	.MACRO __PUTW1SNX
	MOVW R26,R28
	SUBI R26,LOW(-@0)
	SBCI R27,HIGH(-@0)
	LD   R0,X+
	LD   R27,X
	MOV  R26,R0
	SUBI R26,LOW(-@1)
	SBCI R27,HIGH(-@1)
	ST   X+,R30
	ST   X,R31
	.ENDM

	.MACRO __PUTD1SNX
	MOVW R26,R28
	SUBI R26,LOW(-@0)
	SBCI R27,HIGH(-@0)
	LD   R0,X+
	LD   R27,X
	MOV  R26,R0
	SUBI R26,LOW(-@1)
	SBCI R27,HIGH(-@1)
	ST   X+,R30
	ST   X+,R31
	ST   X+,R22
	ST   X,R23
	.ENDM

	.MACRO __MULBRR
	MULS R@0,R@1
	MOVW R30,R0
	.ENDM

	.MACRO __MULBRRU
	MUL  R@0,R@1
	MOVW R30,R0
	.ENDM

	.MACRO __MULBRR0
	MULS R@0,R@1
	.ENDM

	.MACRO __MULBRRU0
	MUL  R@0,R@1
	.ENDM

	.MACRO __MULBNWRU
	LDI  R26,@2
	MUL  R26,R@0
	MOVW R30,R0
	MUL  R26,R@1
	ADD  R31,R0
	.ENDM

;NAME DEFINITIONS FOR GLOBAL VARIABLES ALLOCATED TO REGISTERS
	.DEF _current_state=R5
	.DEF _pass_index=R4
	.DEF _input_complete=R7
	.DEF _check_msg_len=R8
	.DEF _check_msg_len_msb=R9
	.DEF _msg_len=R10
	.DEF _msg_len_msb=R11
	.DEF _wrong_attempts=R12
	.DEF _wrong_attempts_msb=R13

	.CSEG
	.ORG 0x00

;START OF CODE MARKER
__START_OF_CODE:

;INTERRUPT VECTORS
	JMP  __RESET
	JMP  _ext_int0_isr
	JMP  0x00
	JMP  0x00
	JMP  0x00
	JMP  0x00
	JMP  0x00
	JMP  0x00
	JMP  0x00
	JMP  0x00
	JMP  0x00
	JMP  0x00
	JMP  0x00
	JMP  0x00
	JMP  0x00
	JMP  0x00
	JMP  0x00
	JMP  0x00
	JMP  0x00
	JMP  0x00
	JMP  0x00

_tbl10_G100:
	.DB  0x10,0x27,0xE8,0x3,0x64,0x0,0xA,0x0
	.DB  0x1,0x0
_tbl16_G100:
	.DB  0x0,0x10,0x0,0x1,0x10,0x0,0x1,0x0

;GLOBAL REGISTER VARIABLES INITIALIZATION
__REG_VARS:
	.DB  0x0,0x0,0x0,0x0
	.DB  0x11,0x0,0x21,0x0
	.DB  0x0,0x0

_0x9:
	.DB  0x28,0x31,0x2E,0x43,0x68,0x61,0x6E,0x67
	.DB  0x65,0x29,0x28,0x32,0x2E,0x41,0x64,0x64
	.DB  0x29,0x28,0x33,0x2E,0x53,0x68,0x6F,0x77
	.DB  0x29,0x28,0x34,0x2E,0x45,0x78,0x69,0x74
	.DB  0x29
_0xA:
	.DB  0x45,0x6E,0x74,0x65,0x72,0x20,0x50,0x61
	.DB  0x73,0x73,0x77,0x6F,0x72,0x64,0x3A
_0xB:
	.DB  0x31,0x32,0x33,0x34,0x35,0x36,0x37,0x38
	.DB  0x39,0x2A,0x30,0x23
_0x0:
	.DB  0x4E,0x6F,0x20,0x70,0x61,0x73,0x73,0x77
	.DB  0x6F,0x72,0x64,0x73,0x2E,0x0,0x20,0x43
	.DB  0x68,0x61,0x6E,0x67,0x65,0x20,0x50,0x61
	.DB  0x73,0x73,0x77,0x6F,0x72,0x64,0x3A,0x0
	.DB  0x20,0x41,0x64,0x64,0x20,0x50,0x61,0x73
	.DB  0x73,0x77,0x6F,0x72,0x64,0x3A,0x0,0x77
	.DB  0x65,0x6C,0x63,0x6F,0x6D,0x65,0x20,0x48
	.DB  0x4F,0x4D,0x45,0x21,0x0,0x45,0x6E,0x74
	.DB  0x65,0x72,0x20,0x50,0x61,0x73,0x73,0x77
	.DB  0x6F,0x72,0x64,0x3A,0x0
_0x2020060:
	.DB  0x1
_0x2020000:
	.DB  0x2D,0x4E,0x41,0x4E,0x0,0x49,0x4E,0x46
	.DB  0x0

__GLOBAL_INI_TBL:
	.DW  0x0A
	.DW  0x04
	.DW  __REG_VARS*2

	.DW  0x21
	.DW  _main_menu
	.DW  _0x9*2

	.DW  0x0F
	.DW  _check_msg
	.DW  _0xA*2

	.DW  0x0C
	.DW  _KEYPAD
	.DW  _0xB*2

	.DW  0x0E
	.DW  _0x20
	.DW  _0x0*2

	.DW  0x12
	.DW  _0x69
	.DW  _0x0*2+14

	.DW  0x0F
	.DW  _0x69+18
	.DW  _0x0*2+32

	.DW  0x0E
	.DW  _0x69+33
	.DW  _0x0*2+47

	.DW  0x10
	.DW  _0x69+47
	.DW  _0x0*2+61

	.DW  0x10
	.DW  _0x99
	.DW  _0x0*2+61

	.DW  0x01
	.DW  __seed_G101
	.DW  _0x2020060*2

_0xFFFFFFFF:
	.DW  0

#define __GLOBAL_INI_TBL_PRESENT 1

__RESET:
	CLI
	CLR  R30
	OUT  EECR,R30

;INTERRUPT VECTORS ARE PLACED
;AT THE START OF FLASH
	LDI  R31,1
	OUT  GICR,R31
	OUT  GICR,R30
	OUT  MCUCR,R30

;CLEAR R2-R14
	LDI  R24,(14-2)+1
	LDI  R26,2
	CLR  R27
__CLEAR_REG:
	ST   X+,R30
	DEC  R24
	BRNE __CLEAR_REG

;CLEAR SRAM
	LDI  R24,LOW(__CLEAR_SRAM_SIZE)
	LDI  R25,HIGH(__CLEAR_SRAM_SIZE)
	LDI  R26,__SRAM_START
__CLEAR_SRAM:
	ST   X+,R30
	SBIW R24,1
	BRNE __CLEAR_SRAM

;GLOBAL VARIABLES INITIALIZATION
	LDI  R30,LOW(__GLOBAL_INI_TBL*2)
	LDI  R31,HIGH(__GLOBAL_INI_TBL*2)
__GLOBAL_INI_NEXT:
	LPM  R24,Z+
	LPM  R25,Z+
	SBIW R24,0
	BREQ __GLOBAL_INI_END
	LPM  R26,Z+
	LPM  R27,Z+
	LPM  R0,Z+
	LPM  R1,Z+
	MOVW R22,R30
	MOVW R30,R0
__GLOBAL_INI_LOOP:
	LPM  R0,Z+
	ST   X+,R0
	SBIW R24,1
	BRNE __GLOBAL_INI_LOOP
	MOVW R30,R22
	RJMP __GLOBAL_INI_NEXT
__GLOBAL_INI_END:

;HARDWARE STACK POINTER INITIALIZATION
	LDI  R30,LOW(__SRAM_END-__HEAP_SIZE)
	OUT  SPL,R30
	LDI  R30,HIGH(__SRAM_END-__HEAP_SIZE)
	OUT  SPH,R30

;DATA STACK POINTER INITIALIZATION
	LDI  R28,LOW(__SRAM_START+__DSTACK_SIZE)
	LDI  R29,HIGH(__SRAM_START+__DSTACK_SIZE)

	JMP  _main

	.ESEG
	.ORG 0

	.DSEG
	.ORG 0x260

	.CSEG
;// libraries:
;#include <mega32.h>
	#ifndef __SLEEP_DEFINED__
	#define __SLEEP_DEFINED__
	.EQU __se_bit=0x80
	.EQU __sm_mask=0x70
	.EQU __sm_powerdown=0x20
	.EQU __sm_powersave=0x30
	.EQU __sm_standby=0x60
	.EQU __sm_ext_standby=0x70
	.EQU __sm_adc_noise_red=0x10
	.SET power_ctrl_reg=mcucr
	#endif
;#include <delay.h>
;#include <stdio.h>
;#include <stdlib.h>
;#include <string.h>
;
;// states:
;#define CHECK_FOR_PASS 0
;#define MAIN_MENU 1
;#define CHANGE_PASS_MENU 2
;#define ADD_PASS_MENU 3
;#define SHOW_PASS_MENU 4
;#define CONFIRM_STATE 5
;
;// usart states:
;#define FOSC 1000000
;#define BAUD 9600
;#define MYUBRR FOSC/16/BAUD-1
;
;// voltage refrence: AVCC pin
;#define ADC_VREF_TYPE ((0<<REFS1) | (1<<REFS0) | (1<<ADLAR))
;
;// adc initialazation
;void adc_init(){
; 0000 0019 void adc_init(){

	.CSEG
_adc_init:
; .FSTART _adc_init
; 0000 001A 
; 0000 001B     ADMUX=ADC_VREF_TYPE;
	LDI  R30,LOW(96)
	OUT  0x7,R30
; 0000 001C     ADCSRA=(1<<ADEN) | (0<<ADSC) | (1<<ADATE) | (0<<ADIF) | (0<<ADIE) | (1<<ADPS2) | (1<<ADPS1) | (1<<ADPS0);
	LDI  R30,LOW(167)
	OUT  0x6,R30
; 0000 001D     SFIOR=(0<<ADTS2) | (0<<ADTS1) | (0<<ADTS0);
	LDI  R30,LOW(0)
	OUT  0x30,R30
; 0000 001E }
	RET
; .FEND
;
;// reading from adc
;unsigned char read_adc(unsigned char adc_input)
; 0000 0022 {
_read_adc:
; .FSTART _read_adc
; 0000 0023 ADMUX=adc_input | ADC_VREF_TYPE;
	ST   -Y,R26
;	adc_input -> Y+0
	LD   R30,Y
	ORI  R30,LOW(0x60)
	OUT  0x7,R30
; 0000 0024 // Delay needed for the stabilization of the ADC input voltage
; 0000 0025 delay_us(10);
	__DELAY_USB 27
; 0000 0026 // Start the AD conversion
; 0000 0027 ADCSRA|=(1<<ADSC);
	SBI  0x6,6
; 0000 0028 // Wait for the AD conversion to complete
; 0000 0029 while ((ADCSRA & (1<<ADIF))==0);
_0x3:
	SBIS 0x6,4
	RJMP _0x3
; 0000 002A ADCSRA|=(1<<ADIF);
	SBI  0x6,4
; 0000 002B return ADCH;
	IN   R30,0x5
	RJMP _0x20A0007
; 0000 002C }
; .FEND
;
;
;// USART initialization function
;void USART_init(unsigned int ubrr){
; 0000 0030 void USART_init(unsigned int ubrr){
_USART_init:
; .FSTART _USART_init
; 0000 0031      UBRRH = (unsigned char)(ubrr >> 8);
	ST   -Y,R27
	ST   -Y,R26
;	ubrr -> Y+0
	LDD  R30,Y+1
	ANDI R31,HIGH(0x0)
	OUT  0x20,R30
; 0000 0032      UBRRL = (unsigned char)ubrr;
	LD   R30,Y
	OUT  0x9,R30
; 0000 0033 
; 0000 0034      UCSRB = (1 << RXEN)|(1 << TXEN);
	LDI  R30,LOW(24)
	OUT  0xA,R30
; 0000 0035      UCSRC = (1<<URSEL)|(2<<USBS)|(3<<UCSZ0); // Corrected from 'UCDSRC' to 'UCSRC'
	LDI  R30,LOW(150)
	OUT  0x20,R30
; 0000 0036 }
	RJMP _0x20A0005
; .FEND
;
;// USART transmition function
;void USART_transit(unsigned char data)
; 0000 003A {
_USART_transit:
; .FSTART _USART_transit
; 0000 003B     while(!(UCSRA &(1<<UDRE)));
	ST   -Y,R26
;	data -> Y+0
_0x6:
	SBIS 0xB,5
	RJMP _0x6
; 0000 003C     UDR = data;
	LD   R30,Y
	OUT  0xC,R30
; 0000 003D }
	RJMP _0x20A0007
; .FEND
;
;
;char current_state = CHECK_FOR_PASS;
;
;char check_pass_buffer[4];
;char change_pass_buffer[4];
;char add_pass_buffer[4];
;
;char pass_index = 0;
;char input_complete = 0;
;
;char main_menu[] = "(1.Change)(2.Add)(3.Show)(4.Exit)";

	.DSEG
;char check_msg[] = "Enter Password:";
;
;int check_msg_len = 17;// length of the check_msg[]
;int msg_len = 33; // length of the main_menu[]
;
;int wrong_attempts = 0;
;
;
;char KEYPAD[4][3] = {
;    {'1','2','3'},
;    {'4','5','6'},
;    {'7','8','9'},
;    {'*','0','#'}
;};
;
;// Giving LCD command function
;void LCD_command(unsigned char command) {
; 0000 005A void LCD_command(unsigned char command) {

	.CSEG
_LCD_command:
; .FSTART _LCD_command
; 0000 005B     PORTC = command; // send command to data pins
	ST   -Y,R26
;	command -> Y+0
	LD   R30,Y
	OUT  0x15,R30
; 0000 005C     PORTD &= ~(1 << 0); // RS = 0 for command
	CBI  0x12,0
; 0000 005D     PORTD |= (1 << 3); // EN = 1 for enable
	RJMP _0x20A0006
; 0000 005E     delay_ms(2);
; 0000 005F     PORTD &= ~(1 << 3); // EN = 0 for disable
; 0000 0060     delay_ms(2);
; 0000 0061 }
; .FEND
;
;// Sending data to lcd
;void LCD_data(unsigned char data) {
; 0000 0064 void LCD_data(unsigned char data) {
_LCD_data:
; .FSTART _LCD_data
; 0000 0065     PORTC = data; // Send data to data pins
	ST   -Y,R26
;	data -> Y+0
	LD   R30,Y
	OUT  0x15,R30
; 0000 0066     PORTD |= (1 << 0); // RS = 1 for data
	SBI  0x12,0
; 0000 0067     PORTD |= (1 << 3); // EN = 1 for enable
_0x20A0006:
	SBI  0x12,3
; 0000 0068     delay_ms(2);
	CALL SUBOPT_0x0
; 0000 0069     PORTD &= ~(1 << 3); // EN = 0 for disable
	CBI  0x12,3
; 0000 006A     delay_ms(2);
	CALL SUBOPT_0x0
; 0000 006B }
_0x20A0007:
	ADIW R28,1
	RET
; .FEND
;
;// Initialization of lcd
;void LCD_init() {
; 0000 006E void LCD_init() {
_LCD_init:
; .FSTART _LCD_init
; 0000 006F     LCD_command(0x38); // 2 lines, 5x7 matrix
	LDI  R26,LOW(56)
	RCALL _LCD_command
; 0000 0070     LCD_command(0x0C); // Display on, cursor off
	LDI  R26,LOW(12)
	RCALL _LCD_command
; 0000 0071     LCD_command(0x01); // Clear display
	LDI  R26,LOW(1)
	CALL SUBOPT_0x1
; 0000 0072     delay_ms(2);
; 0000 0073     LCD_command(0x06); // Increment cursor
	LDI  R26,LOW(6)
	RCALL _LCD_command
; 0000 0074 }
	RET
; .FEND
;
;void LCD_clear() {
; 0000 0076 void LCD_clear() {
_LCD_clear:
; .FSTART _LCD_clear
; 0000 0077     LCD_command(0x01); // Clear display
	LDI  R26,LOW(1)
	CALL SUBOPT_0x1
; 0000 0078     delay_ms(2); // Delay after clearing the display
; 0000 0079 }
	RET
; .FEND
;
;// Getting whitch key is pressed
;char get_key_press() {
; 0000 007C char get_key_press() {
_get_key_press:
; .FSTART _get_key_press
; 0000 007D     char row, col;
; 0000 007E     for(row = 0; row < 4; row++) {
	ST   -Y,R17
	ST   -Y,R16
;	row -> R17
;	col -> R16
	LDI  R17,LOW(0)
_0xD:
	CPI  R17,4
	BRSH _0xE
; 0000 007F         PORTA = ~(1 << row); // Ground one row at a time
	MOV  R30,R17
	LDI  R26,LOW(1)
	CALL __LSLB12
	COM  R30
	OUT  0x1B,R30
; 0000 0080         col = PINA >> 4; // Read the column inputs
	IN   R30,0x19
	LDI  R31,0
	CALL __ASRW4
	MOV  R16,R30
; 0000 0081         if(col != 0x07) { // If any key is pressed
	CPI  R16,7
	BREQ _0xF
; 0000 0082             if(!(col & 0x01)) return KEYPAD[row][0]; // Check each column
	SBRC R16,0
	RJMP _0x10
	LDI  R26,LOW(3)
	MUL  R17,R26
	MOVW R30,R0
	SUBI R30,LOW(-_KEYPAD)
	SBCI R31,HIGH(-_KEYPAD)
	LD   R30,Z
	RJMP _0x20A0003
; 0000 0083             if(!(col & 0x02)) return KEYPAD[row][1];
_0x10:
	SBRC R16,1
	RJMP _0x11
	LDI  R26,LOW(3)
	MUL  R17,R26
	MOVW R30,R0
	__ADDW1MN _KEYPAD,1
	LD   R30,Z
	RJMP _0x20A0003
; 0000 0084             if(!(col & 0x04)) return KEYPAD[row][2];
_0x11:
	SBRC R16,2
	RJMP _0x12
	LDI  R26,LOW(3)
	MUL  R17,R26
	MOVW R30,R0
	__ADDW1MN _KEYPAD,2
	LD   R30,Z
	RJMP _0x20A0003
; 0000 0085         }
_0x12:
; 0000 0086     }
_0xF:
	SUBI R17,-1
	RJMP _0xD
_0xE:
; 0000 0087     return 0; // No key pressed
	LDI  R30,LOW(0)
	RJMP _0x20A0003
; 0000 0088 }
; .FEND
;
;// Sending string to LCD_data
;void LCD_data_string(char *data) {
; 0000 008B void LCD_data_string(char *data) {
_LCD_data_string:
; .FSTART _LCD_data_string
; 0000 008C     int i = 0;
; 0000 008D     while(data[i] != '\0') {
	ST   -Y,R27
	ST   -Y,R26
	ST   -Y,R17
	ST   -Y,R16
;	*data -> Y+2
;	i -> R16,R17
	__GETWRN 16,17,0
_0x13:
	MOVW R30,R16
	LDD  R26,Y+2
	LDD  R27,Y+2+1
	ADD  R26,R30
	ADC  R27,R31
	LD   R30,X
	CPI  R30,0
	BREQ _0x15
; 0000 008E         LCD_data(data[i]);
	MOVW R30,R16
	LDD  R26,Y+2
	LDD  R27,Y+2+1
	ADD  R26,R30
	ADC  R27,R31
	LD   R26,X
	RCALL _LCD_data
; 0000 008F         i++;
	__ADDWRN 16,17,1
; 0000 0090     }
	RJMP _0x13
_0x15:
; 0000 0091 }
	LDD  R17,Y+1
	LDD  R16,Y+0
	RJMP _0x20A0001
; .FEND
;
;// Writing to eeprom
;void eeprom_write(unsigned int addr, unsigned char dat) {
; 0000 0094 void eeprom_write(unsigned int addr, unsigned char dat) {
_eeprom_write:
; .FSTART _eeprom_write
; 0000 0095     while(EECR & (1 << EEWE));
	ST   -Y,R26
;	addr -> Y+1
;	dat -> Y+0
_0x16:
	SBIC 0x1C,1
	RJMP _0x16
; 0000 0096     EEAR = addr; // EEPROM address register
	LDD  R30,Y+1
	LDD  R31,Y+1+1
	OUT  0x1E+1,R31
	OUT  0x1E,R30
; 0000 0097     EEDR = dat; // EEPROM data register
	LD   R30,Y
	OUT  0x1D,R30
; 0000 0098     EECR |= (1 << EEMWE); // Master Write enable flag
	SBI  0x1C,2
; 0000 0099     EECR |= (1 << EEWE); // Write enable flag
	SBI  0x1C,1
; 0000 009A }
	ADIW R28,3
	RET
; .FEND
;
;// Reading to eeprom
;unsigned char eeprom_read(unsigned int addr) {
; 0000 009D unsigned char eeprom_read(unsigned int addr) {
_eeprom_read:
; .FSTART _eeprom_read
; 0000 009E     while(EECR & (1 << EEWE));
	ST   -Y,R27
	ST   -Y,R26
;	addr -> Y+0
_0x19:
	SBIC 0x1C,1
	RJMP _0x19
; 0000 009F     EEAR = addr;
	LD   R30,Y
	LDD  R31,Y+1
	OUT  0x1E+1,R31
	OUT  0x1E,R30
; 0000 00A0     EECR |= (1 << EERE);
	SBI  0x1C,0
; 0000 00A1     return EEDR;
	IN   R30,0x1D
_0x20A0005:
	ADIW R28,2
	RET
; 0000 00A2 }
; .FEND
;
;// Storing new pass(for add_pass field)
;void store_password(char *password) {
; 0000 00A5 void store_password(char *password) {
_store_password:
; .FSTART _store_password
; 0000 00A6     int i;
; 0000 00A7     unsigned int pass_count = eeprom_read(99) - '0'; // Char to int
; 0000 00A8     unsigned int address = 100 + (pass_count * 4);
; 0000 00A9 
; 0000 00AA     for (i = 0; i < 4; i++) {
	CALL SUBOPT_0x2
;	*password -> Y+6
;	i -> R16,R17
;	pass_count -> R18,R19
;	address -> R20,R21
	MOVW R18,R30
	__MULBNWRU 18,19,4
	SUBI R30,LOW(-100)
	SBCI R31,HIGH(-100)
	MOVW R20,R30
	__GETWRN 16,17,0
_0x1D:
	__CPWRN 16,17,4
	BRGE _0x1E
; 0000 00AB         eeprom_write(address + i, password[i]);
	MOVW R30,R16
	ADD  R30,R20
	ADC  R31,R21
	ST   -Y,R31
	ST   -Y,R30
	MOVW R30,R16
	LDD  R26,Y+8
	LDD  R27,Y+8+1
	ADD  R26,R30
	ADC  R27,R31
	LD   R26,X
	RCALL _eeprom_write
; 0000 00AC     }
	__ADDWRN 16,17,1
	RJMP _0x1D
_0x1E:
; 0000 00AD 
; 0000 00AE     pass_count++;
	__ADDWRN 18,19,1
; 0000 00AF     eeprom_write(99, pass_count + '0'); // Int to char
	LDI  R30,LOW(99)
	LDI  R31,HIGH(99)
	ST   -Y,R31
	ST   -Y,R30
	MOV  R26,R18
	SUBI R26,-LOW(48)
	RCALL _eeprom_write
; 0000 00B0 }
	RJMP _0x20A0002
; .FEND
;
;// Displating all passwords(maximum 6)
;void display_passwords() {
; 0000 00B3 void display_passwords() {
_display_passwords:
; .FSTART _display_passwords
; 0000 00B4     int num;
; 0000 00B5     int i;
; 0000 00B6     int j;
; 0000 00B7     unsigned char pass_count = eeprom_read(99);
; 0000 00B8     num = pass_count - '0';
	SBIW R28,1
	CALL __SAVELOCR6
;	num -> R16,R17
;	i -> R18,R19
;	j -> R20,R21
;	pass_count -> Y+6
	LDI  R26,LOW(99)
	LDI  R27,0
	RCALL _eeprom_read
	STD  Y+6,R30
	LDI  R31,0
	SBIW R30,48
	MOVW R16,R30
; 0000 00B9     if (pass_count == 0) {
	LDD  R30,Y+6
	CPI  R30,0
	BRNE _0x1F
; 0000 00BA         LCD_clear();
	RCALL _LCD_clear
; 0000 00BB         LCD_data_string("No passwords.");
	__POINTW2MN _0x20,0
	RCALL _LCD_data_string
; 0000 00BC         return;
	RJMP _0x20A0004
; 0000 00BD     }
; 0000 00BE 
; 0000 00BF     for (i = 0; i < num; i++) {
_0x1F:
	__GETWRN 18,19,0
_0x22:
	__CPWRR 18,19,16,17
	BRGE _0x23
; 0000 00C0         unsigned int address = 100 + (i * 4);
; 0000 00C1         if (i % 3 == 0 && i != 0) {
	SBIW R28,2
;	pass_count -> Y+8
;	address -> Y+0
	CALL SUBOPT_0x3
	ST   Y,R30
	STD  Y+1,R31
	MOVW R26,R18
	LDI  R30,LOW(3)
	LDI  R31,HIGH(3)
	CALL __MODW21
	SBIW R30,0
	BRNE _0x25
	CLR  R0
	CP   R0,R18
	CPC  R0,R19
	BRNE _0x26
_0x25:
	RJMP _0x24
_0x26:
; 0000 00C2             LCD_command(0xC0);
	LDI  R26,LOW(192)
	RCALL _LCD_command
; 0000 00C3         }
; 0000 00C4         for (j = 0; j < 4; j++) {
_0x24:
	__GETWRN 20,21,0
_0x28:
	__CPWRN 20,21,4
	BRGE _0x29
; 0000 00C5             char ch = eeprom_read(address + j);
; 0000 00C6             LCD_data(ch);
	SBIW R28,1
;	pass_count -> Y+9
;	address -> Y+1
;	ch -> Y+0
	MOVW R30,R20
	LDD  R26,Y+1
	LDD  R27,Y+1+1
	CALL SUBOPT_0x4
	LD   R26,Y
	RCALL _LCD_data
; 0000 00C7         }
	ADIW R28,1
	__ADDWRN 20,21,1
	RJMP _0x28
_0x29:
; 0000 00C8         LCD_data(' ');
	LDI  R26,LOW(32)
	RCALL _LCD_data
; 0000 00C9     }
	ADIW R28,2
	__ADDWRN 18,19,1
	RJMP _0x22
_0x23:
; 0000 00CA }
_0x20A0004:
	CALL __LOADLOCR6
	ADIW R28,7
	RET
; .FEND

	.DSEG
_0x20:
	.BYTE 0xE
;
;// checking the pass
;int check_for_pass(char* entered_pass) {
; 0000 00CD int check_for_pass(char* entered_pass) {

	.CSEG
_check_for_pass:
; .FSTART _check_for_pass
; 0000 00CE     int num_passwords = eeprom_read(99) - '0'; // Number of pass
; 0000 00CF     int i, j;
; 0000 00D0 
; 0000 00D1 
; 0000 00D2     for (i = 0; i < num_passwords; i++) {
	CALL SUBOPT_0x2
;	*entered_pass -> Y+6
;	num_passwords -> R16,R17
;	i -> R18,R19
;	j -> R20,R21
	MOVW R16,R30
	__GETWRN 18,19,0
_0x2B:
	__CPWRR 18,19,16,17
	BRGE _0x2C
; 0000 00D3         unsigned int address = 100 + (i * 4);
; 0000 00D4         int match = 1;
; 0000 00D5 
; 0000 00D6 
; 0000 00D7         for (j = 0; j < 4; j++) {
	CALL SUBOPT_0x5
;	*entered_pass -> Y+10
;	address -> Y+2
;	match -> Y+0
	STD  Y+2,R30
	STD  Y+2+1,R31
	__GETWRN 20,21,0
_0x2E:
	__CPWRN 20,21,4
	BRGE _0x2F
; 0000 00D8             char stored_digit = eeprom_read(address + j);
; 0000 00D9             if (stored_digit != entered_pass[j]) {
	CALL SUBOPT_0x6
;	*entered_pass -> Y+11
;	address -> Y+3
;	match -> Y+1
;	stored_digit -> Y+0
	MOVW R30,R20
	LDD  R26,Y+11
	LDD  R27,Y+11+1
	ADD  R26,R30
	ADC  R27,R31
	LD   R30,X
	LD   R26,Y
	CP   R30,R26
	BREQ _0x30
; 0000 00DA                 match = 0;
	LDI  R30,LOW(0)
	STD  Y+1,R30
	STD  Y+1+1,R30
; 0000 00DB                 break;
	ADIW R28,1
	RJMP _0x2F
; 0000 00DC             }
; 0000 00DD         }
_0x30:
	ADIW R28,1
	__ADDWRN 20,21,1
	RJMP _0x2E
_0x2F:
; 0000 00DE 
; 0000 00DF 
; 0000 00E0         if (match) {
	LD   R30,Y
	LDD  R31,Y+1
	SBIW R30,0
	BREQ _0x31
; 0000 00E1             return 1;
	LDI  R30,LOW(1)
	LDI  R31,HIGH(1)
	ADIW R28,4
	RJMP _0x20A0002
; 0000 00E2         }
; 0000 00E3     }
_0x31:
	ADIW R28,4
	__ADDWRN 18,19,1
	RJMP _0x2B
_0x2C:
; 0000 00E4 
; 0000 00E5     return 0;
	LDI  R30,LOW(0)
	LDI  R31,HIGH(0)
	RJMP _0x20A0002
; 0000 00E6 }
; .FEND
;
;// Sending pass to USART
;void send_current_pass() {
; 0000 00E9 void send_current_pass() {
_send_current_pass:
; .FSTART _send_current_pass
; 0000 00EA     int i;
; 0000 00EB     DDRD.5 = 1;
	ST   -Y,R17
	ST   -Y,R16
;	i -> R16,R17
	SBI  0x11,5
; 0000 00EC     PORTD.5 = 0;
	CBI  0x12,5
; 0000 00ED     PORTD.5 = 1;
	SBI  0x12,5
; 0000 00EE     for (i = 0; i < 4; i++) {
	__GETWRN 16,17,0
_0x39:
	__CPWRN 16,17,4
	BRGE _0x3A
; 0000 00EF         delay_ms(15);
	LDI  R26,LOW(15)
	LDI  R27,0
	CALL _delay_ms
; 0000 00F0         USART_transit(check_pass_buffer[i]);
	LDI  R26,LOW(_check_pass_buffer)
	LDI  R27,HIGH(_check_pass_buffer)
	ADD  R26,R16
	ADC  R27,R17
	LD   R26,X
	RCALL _USART_transit
; 0000 00F1     }
	__ADDWRN 16,17,1
	RJMP _0x39
_0x3A:
; 0000 00F2 }
_0x20A0003:
	LD   R16,Y+
	LD   R17,Y+
	RET
; .FEND
;
;// Changing the pass
;void change_pass(char* change_pass) {
; 0000 00F5 void change_pass(char* change_pass) {
_change_pass:
; .FSTART _change_pass
; 0000 00F6     int num_passwords = eeprom_read(99) - '0';
; 0000 00F7     int i, j;
; 0000 00F8 
; 0000 00F9 
; 0000 00FA     for (i = 0; i < num_passwords; i++) {
	CALL SUBOPT_0x2
;	*change_pass -> Y+6
;	num_passwords -> R16,R17
;	i -> R18,R19
;	j -> R20,R21
	MOVW R16,R30
	__GETWRN 18,19,0
_0x3C:
	__CPWRR 18,19,16,17
	BRLT PC+2
	RJMP _0x3D
; 0000 00FB         unsigned int address = 100 + (i * 4);
; 0000 00FC         int match = 1; // If matched
; 0000 00FD 
; 0000 00FE 
; 0000 00FF         for (j = 0; j < 4; j++) {
	CALL SUBOPT_0x5
;	*change_pass -> Y+10
;	address -> Y+2
;	match -> Y+0
	STD  Y+2,R30
	STD  Y+2+1,R31
	__GETWRN 20,21,0
_0x3F:
	__CPWRN 20,21,4
	BRGE _0x40
; 0000 0100             char stored_digit = eeprom_read(address + j);
; 0000 0101             if (stored_digit != check_pass_buffer[j]) {
	CALL SUBOPT_0x6
;	*change_pass -> Y+11
;	address -> Y+3
;	match -> Y+1
;	stored_digit -> Y+0
	LDI  R26,LOW(_check_pass_buffer)
	LDI  R27,HIGH(_check_pass_buffer)
	ADD  R26,R20
	ADC  R27,R21
	LD   R30,X
	LD   R26,Y
	CP   R30,R26
	BREQ _0x41
; 0000 0102                 match = 0;
	LDI  R30,LOW(0)
	STD  Y+1,R30
	STD  Y+1+1,R30
; 0000 0103                 break;
	ADIW R28,1
	RJMP _0x40
; 0000 0104             }
; 0000 0105         }
_0x41:
	ADIW R28,1
	__ADDWRN 20,21,1
	RJMP _0x3F
_0x40:
; 0000 0106 
; 0000 0107 
; 0000 0108         if (match) {
	LD   R30,Y
	LDD  R31,Y+1
	SBIW R30,0
	BREQ _0x42
; 0000 0109 
; 0000 010A             for(i = 0 ;i<4 ;++i){
	__GETWRN 18,19,0
_0x44:
	__CPWRN 18,19,4
	BRGE _0x45
; 0000 010B                 check_pass_buffer[i] = change_pass[i];
	MOVW R30,R18
	SUBI R30,LOW(-_check_pass_buffer)
	SBCI R31,HIGH(-_check_pass_buffer)
	MOVW R0,R30
	MOVW R30,R18
	LDD  R26,Y+10
	LDD  R27,Y+10+1
	ADD  R26,R30
	ADC  R27,R31
	LD   R30,X
	MOVW R26,R0
	ST   X,R30
; 0000 010C             }
	__ADDWRN 18,19,1
	RJMP _0x44
_0x45:
; 0000 010D             send_current_pass();
	RCALL _send_current_pass
; 0000 010E 
; 0000 010F 
; 0000 0110             for (j = 0; j < 4; j++) {
	__GETWRN 20,21,0
_0x47:
	__CPWRN 20,21,4
	BRGE _0x48
; 0000 0111                 eeprom_write(address + j, change_pass[j]);
	MOVW R30,R20
	LDD  R26,Y+2
	LDD  R27,Y+2+1
	ADD  R30,R26
	ADC  R31,R27
	ST   -Y,R31
	ST   -Y,R30
	MOVW R30,R20
	LDD  R26,Y+12
	LDD  R27,Y+12+1
	ADD  R26,R30
	ADC  R27,R31
	LD   R26,X
	RCALL _eeprom_write
; 0000 0112             }
	__ADDWRN 20,21,1
	RJMP _0x47
_0x48:
; 0000 0113             return;
	ADIW R28,4
	RJMP _0x20A0002
; 0000 0114         }
; 0000 0115     }
_0x42:
	ADIW R28,4
	__ADDWRN 18,19,1
	RJMP _0x3C
_0x3D:
; 0000 0116 
; 0000 0117 }
_0x20A0002:
	CALL __LOADLOCR6
	ADIW R28,8
	RET
; .FEND
;
;// Turning on the buzzer
;void turn_on_buzz_led()
; 0000 011B {
_turn_on_buzz_led:
; .FSTART _turn_on_buzz_led
; 0000 011C     int i;
; 0000 011D     unsigned char adc_value;
; 0000 011E 
; 0000 011F     DDRD |= (1 << DDD4);
	CALL __SAVELOCR4
;	i -> R16,R17
;	adc_value -> R19
	SBI  0x11,4
; 0000 0120     for(i = 0; i < 5; ++i)
	__GETWRN 16,17,0
_0x4A:
	__CPWRN 16,17,5
	BRGE _0x4B
; 0000 0121     {
; 0000 0122         adc_value = read_adc(7); // Read the ADC value from PORTA7
	LDI  R26,LOW(7)
	RCALL _read_adc
	MOV  R19,R30
; 0000 0123         PORTB = adc_value; // Outp
	OUT  0x18,R19
; 0000 0124         PORTD |= (1 << PORTD4);
	SBI  0x12,4
; 0000 0125         delay_ms(100);
	CALL SUBOPT_0x7
; 0000 0126         adc_value = read_adc(7); // Read the ADC value from PORTA7
	LDI  R26,LOW(7)
	RCALL _read_adc
	MOV  R19,R30
; 0000 0127         PORTB = adc_value; // Outp
	OUT  0x18,R19
; 0000 0128         PORTD &=~ ((1 << PORTD4));
	CBI  0x12,4
; 0000 0129         delay_ms(100);
	CALL SUBOPT_0x7
; 0000 012A     }
	__ADDWRN 16,17,1
	RJMP _0x4A
_0x4B:
; 0000 012B 
; 0000 012C     for(i = 0; i < 2; ++i)
	__GETWRN 16,17,0
_0x4D:
	__CPWRN 16,17,2
	BRGE _0x4E
; 0000 012D     {
; 0000 012E 
; 0000 012F         PORTD |= (1 << PORTD4);
	SBI  0x12,4
; 0000 0130         delay_ms(7);
	LDI  R26,LOW(7)
	LDI  R27,0
	CALL _delay_ms
; 0000 0131         PORTD &= ~((1 << PORTD4));
	CBI  0x12,4
; 0000 0132         delay_ms(7);
	LDI  R26,LOW(7)
	LDI  R27,0
	CALL _delay_ms
; 0000 0133     }
	__ADDWRN 16,17,1
	RJMP _0x4D
_0x4E:
; 0000 0134     wrong_attempts = 0;
	CLR  R12
	CLR  R13
; 0000 0135 }
	CALL __LOADLOCR4
_0x20A0001:
	ADIW R28,4
	RET
; .FEND
;
;
;
;interrupt [EXT_INT0] void ext_int0_isr(void) {
; 0000 0139 interrupt [2] void ext_int0_isr(void) {
_ext_int0_isr:
; .FSTART _ext_int0_isr
	ST   -Y,R0
	ST   -Y,R1
	ST   -Y,R15
	ST   -Y,R22
	ST   -Y,R23
	ST   -Y,R24
	ST   -Y,R25
	ST   -Y,R26
	ST   -Y,R27
	ST   -Y,R30
	ST   -Y,R31
	IN   R30,SREG
	ST   -Y,R30
; 0000 013A     char key = get_key_press();
; 0000 013B     PORTA = 0xF0;
	ST   -Y,R17
;	key -> R17
	RCALL _get_key_press
	MOV  R17,R30
	LDI  R30,LOW(240)
	OUT  0x1B,R30
; 0000 013C 
; 0000 013D         if (key && !input_complete) {
	CPI  R17,0
	BREQ _0x50
	TST  R7
	BREQ _0x51
_0x50:
	RJMP _0x4F
_0x51:
; 0000 013E             if(current_state == CHECK_FOR_PASS) {    // Checking if the state is CHECK_FOR_PASS
	TST  R5
	BREQ PC+2
	RJMP _0x52
; 0000 013F                 if (key >= '0' && key <= '9' && pass_index < 4) {
	CPI  R17,48
	BRLO _0x54
	CPI  R17,58
	BRSH _0x54
	LDI  R30,LOW(4)
	CP   R4,R30
	BRLO _0x55
_0x54:
	RJMP _0x53
_0x55:
; 0000 0140                     check_pass_buffer[pass_index++] = key;
	MOV  R30,R4
	INC  R4
	LDI  R31,0
	SUBI R30,LOW(-_check_pass_buffer)
	SBCI R31,HIGH(-_check_pass_buffer)
	CALL SUBOPT_0x8
; 0000 0141                     LCD_data(key);
; 0000 0142                 }
; 0000 0143                 else if(key == '*' && pass_index == 4){ // if the pass_index is 4 waits for "*"
	RJMP _0x56
_0x53:
	CPI  R17,42
	BRNE _0x58
	LDI  R30,LOW(4)
	CP   R30,R4
	BREQ _0x59
_0x58:
	RJMP _0x57
_0x59:
; 0000 0144                     if(check_for_pass(check_pass_buffer)){
	LDI  R26,LOW(_check_pass_buffer)
	LDI  R27,HIGH(_check_pass_buffer)
	RCALL _check_for_pass
	SBIW R30,0
	BREQ _0x5A
; 0000 0145                         int i;
; 0000 0146                         send_current_pass();
	SBIW R28,2
;	i -> Y+0
	RCALL _send_current_pass
; 0000 0147                         current_state = MAIN_MENU;
	CALL SUBOPT_0x9
; 0000 0148                         LCD_clear();
; 0000 0149                         delay_ms(3);
; 0000 014A                         for(i = 0;i<msg_len;++i){
_0x5C:
	CALL SUBOPT_0xA
	BRGE _0x5D
; 0000 014B                             LCD_data(main_menu[i]);
	CALL SUBOPT_0xB
; 0000 014C                         }
	CALL SUBOPT_0xC
	RJMP _0x5C
_0x5D:
; 0000 014D                     }
	RJMP _0x9F
; 0000 014E                     else{
_0x5A:
; 0000 014F                         int i;
; 0000 0150                         pass_index = 0;
	SBIW R28,2
;	i -> Y+0
	CLR  R4
; 0000 0151                         LCD_clear();
	RCALL _LCD_clear
; 0000 0152                         for(i = 0;i<check_msg_len;++i){
	LDI  R30,LOW(0)
	STD  Y+0,R30
	STD  Y+0+1,R30
_0x60:
	LD   R26,Y
	LDD  R27,Y+1
	CP   R26,R8
	CPC  R27,R9
	BRGE _0x61
; 0000 0153                             LCD_data(check_msg[i]);
	LD   R30,Y
	LDD  R31,Y+1
	SUBI R30,LOW(-_check_msg)
	SBCI R31,HIGH(-_check_msg)
	LD   R26,Z
	RCALL _LCD_data
; 0000 0154                         }
	CALL SUBOPT_0xC
	RJMP _0x60
_0x61:
; 0000 0155                         LCD_command(0xC0);
	LDI  R26,LOW(192)
	RCALL _LCD_command
; 0000 0156                         wrong_attempts++;
	MOVW R30,R12
	ADIW R30,1
	MOVW R12,R30
; 0000 0157                         if(wrong_attempts == 3){
	LDI  R30,LOW(3)
	LDI  R31,HIGH(3)
	CP   R30,R12
	CPC  R31,R13
	BRNE _0x62
; 0000 0158                               turn_on_buzz_led();
	RCALL _turn_on_buzz_led
; 0000 0159                         }
; 0000 015A                     }
_0x62:
_0x9F:
	ADIW R28,2
; 0000 015B                 }
; 0000 015C                 else if(key == '#' && pass_index > 0){
	RJMP _0x63
_0x57:
	CPI  R17,35
	BRNE _0x65
	LDI  R30,LOW(0)
	CP   R30,R4
	BRLO _0x66
_0x65:
	RJMP _0x64
_0x66:
; 0000 015D                     pass_index--;
	CALL SUBOPT_0xD
; 0000 015E                     LCD_command(0x10);
; 0000 015F                     LCD_data(' ');
; 0000 0160                     LCD_command(0x10);
; 0000 0161                 }
; 0000 0162             }
_0x64:
_0x63:
_0x56:
; 0000 0163         }
_0x52:
; 0000 0164         if (current_state == MAIN_MENU) {
_0x4F:
	LDI  R30,LOW(1)
	CP   R30,R5
	BRNE _0x67
; 0000 0165             if (key == '1') {
	CPI  R17,49
	BRNE _0x68
; 0000 0166                 delay_ms(10);
	LDI  R26,LOW(10)
	LDI  R27,0
	CALL _delay_ms
; 0000 0167                 current_state = CHANGE_PASS_MENU;
	LDI  R30,LOW(2)
	MOV  R5,R30
; 0000 0168                 pass_index = 0;
	CLR  R4
; 0000 0169                 LCD_clear();
	RCALL _LCD_clear
; 0000 016A                 LCD_data_string(" Change Password:");
	__POINTW2MN _0x69,0
	RCALL _LCD_data_string
; 0000 016B                 LCD_command(0xC1); // Move cursor to the beginning of the second line
	LDI  R26,LOW(193)
	CALL SUBOPT_0x1
; 0000 016C                 delay_ms(2);
; 0000 016D 
; 0000 016E             } else if (key == '2') {
	RJMP _0x6A
_0x68:
	CPI  R17,50
	BRNE _0x6B
; 0000 016F                 current_state = ADD_PASS_MENU;
	LDI  R30,LOW(3)
	MOV  R5,R30
; 0000 0170                 pass_index = 0;
	CLR  R4
; 0000 0171                 LCD_clear();
	RCALL _LCD_clear
; 0000 0172                 LCD_data_string(" Add Password:");
	__POINTW2MN _0x69,18
	RJMP _0xA0
; 0000 0173                 LCD_command(0xC1);
; 0000 0174 
; 0000 0175             } else if (key == '3') {
_0x6B:
	CPI  R17,51
	BRNE _0x6D
; 0000 0176                 current_state = SHOW_PASS_MENU;
	LDI  R30,LOW(4)
	MOV  R5,R30
; 0000 0177                 LCD_clear();
	RCALL _LCD_clear
; 0000 0178                 display_passwords();
	RCALL _display_passwords
; 0000 0179                 input_complete = 1; // Set flag to wait for '*'
	LDI  R30,LOW(1)
	MOV  R7,R30
; 0000 017A             } else if (key == '4') {
	RJMP _0x6E
_0x6D:
	CPI  R17,52
	BRNE _0x6F
; 0000 017B                 LCD_clear();
	RCALL _LCD_clear
; 0000 017C                 LCD_data_string("welcome HOME!");
	__POINTW2MN _0x69,33
	RCALL _LCD_data_string
; 0000 017D                 delay_ms(100);
	CALL SUBOPT_0x7
; 0000 017E                 current_state = CHECK_FOR_PASS;
	CLR  R5
; 0000 017F                 LCD_clear();
	RCALL _LCD_clear
; 0000 0180                 pass_index = 0; // Reset pass_index
	CLR  R4
; 0000 0181                 input_complete = 0;
	CLR  R7
; 0000 0182                 LCD_clear();
	RCALL _LCD_clear
; 0000 0183                 LCD_data_string("Enter Password:");
	__POINTW2MN _0x69,47
_0xA0:
	RCALL _LCD_data_string
; 0000 0184                 LCD_command(0xC1);
	LDI  R26,LOW(193)
	RCALL _LCD_command
; 0000 0185 
; 0000 0186             }
; 0000 0187         }
_0x6F:
_0x6E:
_0x6A:
; 0000 0188         else if (current_state == CHANGE_PASS_MENU) {
	RJMP _0x70
_0x67:
	LDI  R30,LOW(2)
	CP   R30,R5
	BRNE _0x71
; 0000 0189             if (key >= '0' && key <= '9' && pass_index < 4) {
	CPI  R17,48
	BRLO _0x73
	CPI  R17,58
	BRSH _0x73
	LDI  R30,LOW(4)
	CP   R4,R30
	BRLO _0x74
_0x73:
	RJMP _0x72
_0x74:
; 0000 018A                 change_pass_buffer[pass_index++] = key;
	MOV  R30,R4
	INC  R4
	LDI  R31,0
	SUBI R30,LOW(-_change_pass_buffer)
	SBCI R31,HIGH(-_change_pass_buffer)
	CALL SUBOPT_0x8
; 0000 018B                 LCD_data(key);
; 0000 018C                 if (pass_index == 4) {
	LDI  R30,LOW(4)
	CP   R30,R4
	BRNE _0x75
; 0000 018D                     input_complete = 1;
	LDI  R30,LOW(1)
	MOV  R7,R30
; 0000 018E                 }
; 0000 018F             }
_0x75:
; 0000 0190             else if(key == '*' && pass_index == 4){
	RJMP _0x76
_0x72:
	CPI  R17,42
	BRNE _0x78
	LDI  R30,LOW(4)
	CP   R30,R4
	BREQ _0x79
_0x78:
	RJMP _0x77
_0x79:
; 0000 0191                 int i;
; 0000 0192                 change_pass(change_pass_buffer);
	SBIW R28,2
;	i -> Y+0
	LDI  R26,LOW(_change_pass_buffer)
	LDI  R27,HIGH(_change_pass_buffer)
	RCALL _change_pass
; 0000 0193                 current_state = MAIN_MENU;
	CALL SUBOPT_0x9
; 0000 0194                 LCD_clear();
; 0000 0195                 delay_ms(3);
; 0000 0196                 for(i = 0;i<msg_len;++i){
_0x7B:
	CALL SUBOPT_0xA
	BRGE _0x7C
; 0000 0197                     LCD_data(main_menu[i]);
	CALL SUBOPT_0xB
; 0000 0198                 }
	CALL SUBOPT_0xC
	RJMP _0x7B
_0x7C:
; 0000 0199                 delay_ms(3);
	CALL SUBOPT_0xE
; 0000 019A             }
; 0000 019B             else if(key == '#' && pass_index > 0){
	RJMP _0x7D
_0x77:
	CPI  R17,35
	BRNE _0x7F
	LDI  R30,LOW(0)
	CP   R30,R4
	BRLO _0x80
_0x7F:
	RJMP _0x7E
_0x80:
; 0000 019C                 pass_index--;
	CALL SUBOPT_0xD
; 0000 019D                 LCD_command(0x10);
; 0000 019E                 LCD_data(' ');
; 0000 019F                 LCD_command(0x10);
; 0000 01A0             }
; 0000 01A1         }
_0x7E:
_0x7D:
_0x76:
; 0000 01A2         else if (current_state == ADD_PASS_MENU) {
	RJMP _0x81
_0x71:
	LDI  R30,LOW(3)
	CP   R30,R5
	BRNE _0x82
; 0000 01A3             if (key >= '0' && key <= '9' && pass_index < 4) {
	CPI  R17,48
	BRLO _0x84
	CPI  R17,58
	BRSH _0x84
	LDI  R30,LOW(4)
	CP   R4,R30
	BRLO _0x85
_0x84:
	RJMP _0x83
_0x85:
; 0000 01A4                 add_pass_buffer[pass_index++] = key;
	MOV  R30,R4
	INC  R4
	LDI  R31,0
	SUBI R30,LOW(-_add_pass_buffer)
	SBCI R31,HIGH(-_add_pass_buffer)
	CALL SUBOPT_0x8
; 0000 01A5                 LCD_data(key);
; 0000 01A6                 if (pass_index == 4) {
	LDI  R30,LOW(4)
	CP   R30,R4
	BRNE _0x86
; 0000 01A7                     input_complete = 1;
	LDI  R30,LOW(1)
	MOV  R7,R30
; 0000 01A8                 }
; 0000 01A9             }
_0x86:
; 0000 01AA             else if(key == '*' && pass_index == 4){
	RJMP _0x87
_0x83:
	CPI  R17,42
	BRNE _0x89
	LDI  R30,LOW(4)
	CP   R30,R4
	BREQ _0x8A
_0x89:
	RJMP _0x88
_0x8A:
; 0000 01AB                 int i;
; 0000 01AC                store_password(add_pass_buffer);
	SBIW R28,2
;	i -> Y+0
	LDI  R26,LOW(_add_pass_buffer)
	LDI  R27,HIGH(_add_pass_buffer)
	RCALL _store_password
; 0000 01AD                current_state = MAIN_MENU;
	CALL SUBOPT_0x9
; 0000 01AE                LCD_clear();
; 0000 01AF                delay_ms(3);
; 0000 01B0                for(i = 0;i<msg_len ;++i){
_0x8C:
	CALL SUBOPT_0xA
	BRGE _0x8D
; 0000 01B1                     LCD_data(main_menu[i]);
	CALL SUBOPT_0xB
; 0000 01B2                }
	CALL SUBOPT_0xC
	RJMP _0x8C
_0x8D:
; 0000 01B3                delay_ms(3);
	CALL SUBOPT_0xE
; 0000 01B4 
; 0000 01B5             }
; 0000 01B6             else if(key == '#' && pass_index > 0){
	RJMP _0x8E
_0x88:
	CPI  R17,35
	BRNE _0x90
	LDI  R30,LOW(0)
	CP   R30,R4
	BRLO _0x91
_0x90:
	RJMP _0x8F
_0x91:
; 0000 01B7                 pass_index--;
	CALL SUBOPT_0xD
; 0000 01B8                 LCD_command(0x10);
; 0000 01B9                 LCD_data(' ');
; 0000 01BA                 LCD_command(0x10);
; 0000 01BB             }
; 0000 01BC         }
_0x8F:
_0x8E:
_0x87:
; 0000 01BD 
; 0000 01BE         else if (input_complete) {
	RJMP _0x92
_0x82:
	TST  R7
	BREQ _0x93
; 0000 01BF             if (key == '*') {
	CPI  R17,42
	BRNE _0x94
; 0000 01C0                 int i;
; 0000 01C1                 input_complete = 0;
	SBIW R28,2
;	i -> Y+0
	CLR  R7
; 0000 01C2                 current_state = MAIN_MENU;
	CALL SUBOPT_0x9
; 0000 01C3                 LCD_clear();
; 0000 01C4                 delay_ms(3);
; 0000 01C5                 for (i= 0;i<msg_len;++i) {
_0x96:
	CALL SUBOPT_0xA
	BRGE _0x97
; 0000 01C6                     LCD_data(main_menu[i]);
	CALL SUBOPT_0xB
; 0000 01C7                 }
	CALL SUBOPT_0xC
	RJMP _0x96
_0x97:
; 0000 01C8                 delay_ms(3);
	CALL SUBOPT_0xE
; 0000 01C9             }
; 0000 01CA         }
_0x94:
; 0000 01CB }
_0x93:
_0x92:
_0x81:
_0x70:
	LD   R17,Y+
	LD   R30,Y+
	OUT  SREG,R30
	LD   R31,Y+
	LD   R30,Y+
	LD   R27,Y+
	LD   R26,Y+
	LD   R25,Y+
	LD   R24,Y+
	LD   R23,Y+
	LD   R22,Y+
	LD   R15,Y+
	LD   R1,Y+
	LD   R0,Y+
	RETI
; .FEND

	.DSEG
_0x69:
	.BYTE 0x3F
;
;
;void main() {
; 0000 01CE void main() {

	.CSEG
_main:
; .FSTART _main
; 0000 01CF     USART_init(MYUBRR);
	LDI  R26,LOW(5)
	LDI  R27,0
	RCALL _USART_init
; 0000 01D0     adc_init();
	RCALL _adc_init
; 0000 01D1     DDRA &= ~(1 << 7); // Configure PORTA7 as input FOR ADC
	CBI  0x1A,7
; 0000 01D2     DDRA = 0x0F; // Lower nibble as output (rows), upper nibble as input (columns)
	LDI  R30,LOW(15)
	OUT  0x1A,R30
; 0000 01D3     PORTA = 0xF0;
	LDI  R30,LOW(240)
	OUT  0x1B,R30
; 0000 01D4     GICR |= (1 << INT0);
	IN   R30,0x3B
	ORI  R30,0x40
	OUT  0x3B,R30
; 0000 01D5     MCUCR |= (1 << ISC01) | (1 << ISC00);
	IN   R30,0x35
	ORI  R30,LOW(0x3)
	OUT  0x35,R30
; 0000 01D6 
; 0000 01D7 
; 0000 01D8     DDRD |= (1<<0) | (1<<3); // Set PORTD as output for LCD control signals
	IN   R30,0x11
	ORI  R30,LOW(0x9)
	OUT  0x11,R30
; 0000 01D9     DDRB = 0xFF;
	LDI  R30,LOW(255)
	OUT  0x17,R30
; 0000 01DA     DDRC = 0xFF; // Set PORTC as output for LCD data
	OUT  0x14,R30
; 0000 01DB     LCD_init(); // Initialize LCD
	RCALL _LCD_init
; 0000 01DC     LCD_clear(); // Clear the display
	RCALL _LCD_clear
; 0000 01DD     #asm("sei"); // Enable global interrupts
	sei
; 0000 01DE 
; 0000 01DF     if (eeprom_read(99) == 0xFF) { // If uninitialized
	LDI  R26,LOW(99)
	LDI  R27,0
	RCALL _eeprom_read
	CPI  R30,LOW(0xFF)
	BRNE _0x98
; 0000 01E0         eeprom_write(99, '0');
	LDI  R30,LOW(99)
	LDI  R31,HIGH(99)
	ST   -Y,R31
	ST   -Y,R30
	LDI  R26,LOW(48)
	RCALL _eeprom_write
; 0000 01E1     }
; 0000 01E2 
; 0000 01E3     LCD_data_string("Enter Password:");
_0x98:
	__POINTW2MN _0x99,0
	RCALL _LCD_data_string
; 0000 01E4     LCD_command(0xC0);
	LDI  R26,LOW(192)
	RCALL _LCD_command
; 0000 01E5 
; 0000 01E6     while (1) {
_0x9A:
; 0000 01E7             delay_ms(15);
	LDI  R26,LOW(15)
	LDI  R27,0
	CALL _delay_ms
; 0000 01E8             if(current_state == MAIN_MENU){
	LDI  R30,LOW(1)
	CP   R30,R5
	BRNE _0x9D
; 0000 01E9                 delay_ms(5);
	LDI  R26,LOW(5)
	LDI  R27,0
	CALL _delay_ms
; 0000 01EA                 LCD_command(0x18); // Shift display
	LDI  R26,LOW(24)
	RCALL _LCD_command
; 0000 01EB             }
; 0000 01EC     }
_0x9D:
	RJMP _0x9A
; 0000 01ED }
_0x9E:
	RJMP _0x9E
; .FEND

	.DSEG
_0x99:
	.BYTE 0x10
	#ifndef __SLEEP_DEFINED__
	#define __SLEEP_DEFINED__
	.EQU __se_bit=0x80
	.EQU __sm_mask=0x70
	.EQU __sm_powerdown=0x20
	.EQU __sm_powersave=0x30
	.EQU __sm_standby=0x60
	.EQU __sm_ext_standby=0x70
	.EQU __sm_adc_noise_red=0x10
	.SET power_ctrl_reg=mcucr
	#endif

	.CSEG

	.CSEG

	.DSEG

	.CSEG

	.CSEG

	.CSEG

	.CSEG

	.DSEG
_check_pass_buffer:
	.BYTE 0x4
_change_pass_buffer:
	.BYTE 0x4
_add_pass_buffer:
	.BYTE 0x4
_main_menu:
	.BYTE 0x22
_check_msg:
	.BYTE 0x10
_KEYPAD:
	.BYTE 0xC
__seed_G101:
	.BYTE 0x4

	.CSEG
;OPTIMIZER ADDED SUBROUTINE, CALLED 5 TIMES, CODE SIZE REDUCTION:5 WORDS
SUBOPT_0x0:
	LDI  R26,LOW(2)
	LDI  R27,0
	JMP  _delay_ms

;OPTIMIZER ADDED SUBROUTINE, CALLED 3 TIMES, CODE SIZE REDUCTION:1 WORDS
SUBOPT_0x1:
	CALL _LCD_command
	RJMP SUBOPT_0x0

;OPTIMIZER ADDED SUBROUTINE, CALLED 3 TIMES, CODE SIZE REDUCTION:13 WORDS
SUBOPT_0x2:
	ST   -Y,R27
	ST   -Y,R26
	CALL __SAVELOCR6
	LDI  R26,LOW(99)
	LDI  R27,0
	CALL _eeprom_read
	LDI  R31,0
	SBIW R30,48
	RET

;OPTIMIZER ADDED SUBROUTINE, CALLED 3 TIMES, CODE SIZE REDUCTION:3 WORDS
SUBOPT_0x3:
	MOVW R30,R18
	CALL __LSLW2
	SUBI R30,LOW(-100)
	SBCI R31,HIGH(-100)
	RET

;OPTIMIZER ADDED SUBROUTINE, CALLED 3 TIMES, CODE SIZE REDUCTION:3 WORDS
SUBOPT_0x4:
	ADD  R26,R30
	ADC  R27,R31
	CALL _eeprom_read
	ST   Y,R30
	RET

;OPTIMIZER ADDED SUBROUTINE, CALLED 2 TIMES, CODE SIZE REDUCTION:2 WORDS
SUBOPT_0x5:
	SBIW R28,4
	LDI  R30,LOW(1)
	ST   Y,R30
	LDI  R30,LOW(0)
	STD  Y+1,R30
	RJMP SUBOPT_0x3

;OPTIMIZER ADDED SUBROUTINE, CALLED 2 TIMES, CODE SIZE REDUCTION:1 WORDS
SUBOPT_0x6:
	SBIW R28,1
	MOVW R30,R20
	LDD  R26,Y+3
	LDD  R27,Y+3+1
	RJMP SUBOPT_0x4

;OPTIMIZER ADDED SUBROUTINE, CALLED 3 TIMES, CODE SIZE REDUCTION:1 WORDS
SUBOPT_0x7:
	LDI  R26,LOW(100)
	LDI  R27,0
	JMP  _delay_ms

;OPTIMIZER ADDED SUBROUTINE, CALLED 3 TIMES, CODE SIZE REDUCTION:1 WORDS
SUBOPT_0x8:
	ST   Z,R17
	MOV  R26,R17
	JMP  _LCD_data

;OPTIMIZER ADDED SUBROUTINE, CALLED 4 TIMES, CODE SIZE REDUCTION:24 WORDS
SUBOPT_0x9:
	LDI  R30,LOW(1)
	MOV  R5,R30
	CALL _LCD_clear
	LDI  R26,LOW(3)
	LDI  R27,0
	CALL _delay_ms
	LDI  R30,LOW(0)
	STD  Y+0,R30
	STD  Y+0+1,R30
	RET

;OPTIMIZER ADDED SUBROUTINE, CALLED 4 TIMES, CODE SIZE REDUCTION:3 WORDS
SUBOPT_0xA:
	LD   R26,Y
	LDD  R27,Y+1
	CP   R26,R10
	CPC  R27,R11
	RET

;OPTIMIZER ADDED SUBROUTINE, CALLED 4 TIMES, CODE SIZE REDUCTION:12 WORDS
SUBOPT_0xB:
	LD   R30,Y
	LDD  R31,Y+1
	SUBI R30,LOW(-_main_menu)
	SBCI R31,HIGH(-_main_menu)
	LD   R26,Z
	JMP  _LCD_data

;OPTIMIZER ADDED SUBROUTINE, CALLED 5 TIMES, CODE SIZE REDUCTION:9 WORDS
SUBOPT_0xC:
	LD   R30,Y
	LDD  R31,Y+1
	ADIW R30,1
	ST   Y,R30
	STD  Y+1,R31
	RET

;OPTIMIZER ADDED SUBROUTINE, CALLED 3 TIMES, CODE SIZE REDUCTION:13 WORDS
SUBOPT_0xD:
	DEC  R4
	LDI  R26,LOW(16)
	CALL _LCD_command
	LDI  R26,LOW(32)
	CALL _LCD_data
	LDI  R26,LOW(16)
	JMP  _LCD_command

;OPTIMIZER ADDED SUBROUTINE, CALLED 3 TIMES, CODE SIZE REDUCTION:3 WORDS
SUBOPT_0xE:
	LDI  R26,LOW(3)
	LDI  R27,0
	CALL _delay_ms
	ADIW R28,2
	RET


	.CSEG
_delay_ms:
	adiw r26,0
	breq __delay_ms1
__delay_ms0:
	wdr
	__DELAY_USW 0x7D0
	sbiw r26,1
	brne __delay_ms0
__delay_ms1:
	ret

__ANEGW1:
	NEG  R31
	NEG  R30
	SBCI R31,0
	RET

__LSLB12:
	TST  R30
	MOV  R0,R30
	MOV  R30,R26
	BREQ __LSLB12R
__LSLB12L:
	LSL  R30
	DEC  R0
	BRNE __LSLB12L
__LSLB12R:
	RET

__LSLW2:
	LSL  R30
	ROL  R31
	LSL  R30
	ROL  R31
	RET

__ASRW4:
	ASR  R31
	ROR  R30
__ASRW3:
	ASR  R31
	ROR  R30
__ASRW2:
	ASR  R31
	ROR  R30
	ASR  R31
	ROR  R30
	RET

__DIVW21U:
	CLR  R0
	CLR  R1
	LDI  R25,16
__DIVW21U1:
	LSL  R26
	ROL  R27
	ROL  R0
	ROL  R1
	SUB  R0,R30
	SBC  R1,R31
	BRCC __DIVW21U2
	ADD  R0,R30
	ADC  R1,R31
	RJMP __DIVW21U3
__DIVW21U2:
	SBR  R26,1
__DIVW21U3:
	DEC  R25
	BRNE __DIVW21U1
	MOVW R30,R26
	MOVW R26,R0
	RET

__MODW21:
	CLT
	SBRS R27,7
	RJMP __MODW211
	COM  R26
	COM  R27
	ADIW R26,1
	SET
__MODW211:
	SBRC R31,7
	RCALL __ANEGW1
	RCALL __DIVW21U
	MOVW R30,R26
	BRTC __MODW212
	RCALL __ANEGW1
__MODW212:
	RET

__SAVELOCR6:
	ST   -Y,R21
__SAVELOCR5:
	ST   -Y,R20
__SAVELOCR4:
	ST   -Y,R19
__SAVELOCR3:
	ST   -Y,R18
__SAVELOCR2:
	ST   -Y,R17
	ST   -Y,R16
	RET

__LOADLOCR6:
	LDD  R21,Y+5
__LOADLOCR5:
	LDD  R20,Y+4
__LOADLOCR4:
	LDD  R19,Y+3
__LOADLOCR3:
	LDD  R18,Y+2
__LOADLOCR2:
	LDD  R17,Y+1
	LD   R16,Y
	RET

;END OF CODE MARKER
__END_OF_CODE:
