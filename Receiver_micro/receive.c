#include <.\image1\frame1.h>
#include <.\image2\frame2.h>

// Libraries:
#include <mega32.h>
#include <io.h>
#include <delay.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

// States
#define FOSC 1000000
#define BAUD 9600
#define MYUBRR FOSC / 16 / BAUD - 1
#define MAIN_STATE 0
#define PASS_STATE 1

char current_state = MAIN_STATE;
// Graphic Display functions
#include <glcd.h>
// Font used for displaying text
// on the graphic display
#include <font5x7.h>

// Declare your global variables here
void g_lcd_init(){
// Declare your local variables here
// Variable used to store graphic display
// controller initialization data
GLCDINIT_t glcd_init_data;

// Input/Output Ports initialization
// Port A initialization
// Function: Bit7=In Bit6=In Bit5=In Bit4=In Bit3=In Bit2=In Bit1=In Bit0=In 
DDRA=(0<<DDA7) | (0<<DDA6) | (0<<DDA5) | (0<<DDA4) | (0<<DDA3) | (0<<DDA2) | (0<<DDA1) | (0<<DDA0);
// State: Bit7=T Bit6=T Bit5=T Bit4=T Bit3=T Bit2=T Bit1=T Bit0=T 
PORTA=(0<<PORTA7) | (0<<PORTA6) | (0<<PORTA5) | (0<<PORTA4) | (0<<PORTA3) | (0<<PORTA2) | (0<<PORTA1) | (0<<PORTA0);

// Port B initialization
// Function: Bit7=In Bit6=In Bit5=In Bit4=In Bit3=In Bit2=In Bit1=In Bit0=In 
DDRB=(0<<DDB7) | (0<<DDB6) | (0<<DDB5) | (0<<DDB4) | (0<<DDB3) | (0<<DDB2) | (0<<DDB1) | (0<<DDB0);
// State: Bit7=T Bit6=T Bit5=T Bit4=T Bit3=T Bit2=T Bit1=T Bit0=T 
PORTB=(0<<PORTB7) | (0<<PORTB6) | (0<<PORTB5) | (0<<PORTB4) | (0<<PORTB3) | (0<<PORTB2) | (0<<PORTB1) | (0<<PORTB0);

// Clock source: System Clock
// Clock value: Timer 0 Stopped
// Mode: Normal top=0xFF
// OC0 output: Disconnected
TCCR0=(0<<WGM00) | (0<<COM01) | (0<<COM00) | (0<<WGM01) | (0<<CS02) | (0<<CS01) | (0<<CS00);
TCNT0=0x00;
OCR0=0x00;

// Timer/Counter 1 initialization
// Clock source: System Clock
// Clock value: Timer1 Stopped
// Mode: Normal top=0xFFFF
// OC1A output: Disconnected
// OC1B output: Disconnected
// Noise Canceler: Off
// Input Capture on Falling Edge
// Timer1 Overflow Interrupt: Off
// Input Capture Interrupt: Off
// Compare A Match Interrupt: Off
// Compare B Match Interrupt: Off
TCCR1A=(0<<COM1A1) | (0<<COM1A0) | (0<<COM1B1) | (0<<COM1B0) | (0<<WGM11) | (0<<WGM10);
TCCR1B=(0<<ICNC1) | (0<<ICES1) | (0<<WGM13) | (0<<WGM12) | (0<<CS12) | (0<<CS11) | (0<<CS10);
TCNT1H=0x00;
TCNT1L=0x00;
ICR1H=0x00;
ICR1L=0x00;
OCR1AH=0x00;
OCR1AL=0x00;
OCR1BH=0x00;
OCR1BL=0x00;

// Timer/Counter 2 initialization
// Clock source: System Clock
// Clock value: Timer2 Stopped
// Mode: Normal top=0xFF
// OC2 output: Disconnected
ASSR=0<<AS2;
TCCR2=(0<<PWM2) | (0<<COM21) | (0<<COM20) | (0<<CTC2) | (0<<CS22) | (0<<CS21) | (0<<CS20);
TCNT2=0x00;
OCR2=0x00;

// Timer(s)/Counter(s) Interrupt(s) initialization
TIMSK=(0<<OCIE2) | (0<<TOIE2) | (0<<TICIE1) | (0<<OCIE1A) | (0<<OCIE1B) | (0<<TOIE1) | (0<<OCIE0) | (0<<TOIE0);

// External Interrupt(s) initialization
// INT0: Off
// INT1: Off
// INT2: Off
MCUCR=(0<<ISC11) | (0<<ISC10) | (0<<ISC01) | (0<<ISC00);
MCUCSR=(0<<ISC2);

// USART initialization
// USART disabled
UCSRB=(0<<RXCIE) | (0<<TXCIE) | (0<<UDRIE) | (0<<RXEN) | (0<<TXEN) | (0<<UCSZ2) | (0<<RXB8) | (0<<TXB8);

// Analog Comparator initialization
// Analog Comparator: Off
// The Analog Comparator's positive input is
// connected to the AIN0 pin
// The Analog Comparator's negative input is
// connected to the AIN1 pin
ACSR=(1<<ACD) | (0<<ACBG) | (0<<ACO) | (0<<ACI) | (0<<ACIE) | (0<<ACIC) | (0<<ACIS1) | (0<<ACIS0);
SFIOR=(0<<ACME);

// ADC initialization
// ADC disabled
ADCSRA=(0<<ADEN) | (0<<ADSC) | (0<<ADATE) | (0<<ADIF) | (0<<ADIE) | (0<<ADPS2) | (0<<ADPS1) | (0<<ADPS0);

// SPI initialization
// SPI disabled
SPCR=(0<<SPIE) | (0<<SPE) | (0<<DORD) | (0<<MSTR) | (0<<CPOL) | (0<<CPHA) | (0<<SPR1) | (0<<SPR0);

// TWI initialization
// TWI disabled
TWCR=(0<<TWEA) | (0<<TWSTA) | (0<<TWSTO) | (0<<TWEN) | (0<<TWIE);

// Graphic Display Controller initialization
// The KS0108 connections are specified in the
// Project|Configure|C Compiler|Libraries|Graphic Display menu:
// DB0 - PORTA Bit 0
// DB1 - PORTA Bit 1
// DB2 - PORTA Bit 2
// DB3 - PORTA Bit 3
// DB4 - PORTA Bit 4
// DB5 - PORTA Bit 5
// DB6 - PORTA Bit 6
// DB7 - PORTA Bit 7
// E - PORTB Bit 2
// RD /WR - PORTB Bit 3
// RS - PORTB Bit 4
// /RST - PORTB Bit 5
// /CS1 - PORTB Bit 7
// /CS2 - PORTB Bit 6

// Specify the current font for displaying text
glcd_init_data.font=font5x7;
// No function is used for reading
// image data from external memory
glcd_init_data.readxmem=NULL;
// No function is used for writing
// image data to external memory
glcd_init_data.writexmem=NULL;

glcd_init(&glcd_init_data);
}
// Initialization of USART_int
void USART_Init(unsigned int ubrr)
{
    UBRRH = (unsigned char)(ubrr >> 8);
    UBRRL = (unsigned char)ubrr;

    UCSRB = (1 << RXEN) | (1 << RXCIE); // Enable RXCIE

    UCSRC = (1 << URSEL) | (1 << USBS) | (1 << UCSZ1) | (1 << UCSZ0);
}

// USART_Receive
unsigned char USART_Receive(void)
{
    while (!(UCSRA & (1 << RXC)));
    return UDR;
}

char current_pass[] = "current pass:";
char message[] = "asadi 40117503 | soleimani 40124603";

// Giving LCD commands
void LCD_command(unsigned char command)
{
    PORTC = command;    // Send command to data pins
    PORTB &= ~(1 << 0); // RS = 0 for command
    PORTB |= (1 << 1);  // EN = 1 for enable
    delay_ms(2);
    PORTB &= ~(1 << 1); // EN = 0 for disable
    delay_ms(2);
}

// Sending data to LCD
void LCD_data(unsigned char data)
{
    PORTC = data;      // Send data to data pins
    PORTB |= (1 << 0); // RS = 1 for data
    PORTB |= (1 << 1); // EN = 1 for enable
    delay_ms(2);
    PORTB &= ~(1 << 1); // EN = 0 for disable
    delay_ms(2);
}

// Initialization of lcd
void LCD_init()
{
    LCD_command(0x38); // 2 lines, 5x7 matrix
    delay_ms(2);       
    LCD_command(0x0C); // Display on, cursor off
    delay_ms(2);
    LCD_command(0x01); // Clear display
    delay_ms(2);
    LCD_command(0x06); // Increment cursor
    delay_ms(2);
}

// Clear LCD
void LCD_clear()
{
    LCD_command(0x01); 
    delay_ms(2);      
}
void LCD_data_string(char *data)
{
    int i = 0;
    while (data[i] != '\0')
    {
        LCD_data(data[i]);
        i++;
    }
}

char recieved_from_usart[5] = {0};
int i = 0;

// Handling incoming usart messages
interrupt [USART_RXC] void usart_rx_isr(void)
{
    char x = USART_Receive();
    recieved_from_usart[i] = x;
    delay_ms(15);
    
    i++;
    if(i == 4) {
        current_state = PASS_STATE;
        LCD_clear(); 
        i = 0; 
        LCD_data_string(current_pass);
        LCD_command(0xC0);
        LCD_data_string(recieved_from_usart);
        delay_ms(1000);
        LCD_clear();
        LCD_data_string(message);
        current_state = MAIN_STATE;

        
     }
}

void main(void) {
    g_lcd_init();
    DDRC = 0xFF;
    DDRB = 0xFF;
    USART_Init(MYUBRR);

    LCD_init();
    LCD_data_string(message);
    #asm("sei")

    while (1){
        
        if(current_state == MAIN_STATE){
            LCD_command(0x18);         
            delay_ms(8);
            glcd_putimagef(0, 0, test,GLCD_PUTCOPY);
            glcd_putimagef(0, 0, test2  ,GLCD_PUTCOPY);
          
        }
         
    }
}