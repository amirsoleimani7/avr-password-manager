// libraries: 
#include <mega32.h>
#include <delay.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

// states:
#define CHECK_FOR_PASS 0
#define MAIN_MENU 1
#define CHANGE_PASS_MENU 2
#define ADD_PASS_MENU 3
#define SHOW_PASS_MENU 4
#define CONFIRM_STATE 5

// usart states:
#define FOSC 1000000 
#define BAUD 9600 
#define MYUBRR FOSC/16/BAUD-1 

// voltage refrence: AVCC pin
#define ADC_VREF_TYPE ((0<<REFS1) | (1<<REFS0) | (1<<ADLAR))

// adc initialazation 
void adc_init(){

    ADMUX=ADC_VREF_TYPE;
    ADCSRA=(1<<ADEN) | (0<<ADSC) | (1<<ADATE) | (0<<ADIF) | (0<<ADIE) | (1<<ADPS2) | (1<<ADPS1) | (1<<ADPS0);
    SFIOR=(0<<ADTS2) | (0<<ADTS1) | (0<<ADTS0);
}

// reading from adc
unsigned char read_adc(unsigned char adc_input)
{
ADMUX=adc_input | ADC_VREF_TYPE;
// Delay needed for the stabilization of the ADC input voltage
delay_us(10);
// Start the AD conversion
ADCSRA|=(1<<ADSC);
// Wait for the AD conversion to complete
while ((ADCSRA & (1<<ADIF))==0);
ADCSRA|=(1<<ADIF);
return ADCH;
}


// USART initialization function
void USART_init(unsigned int ubrr){
     UBRRH = (unsigned char)(ubrr >> 8);
     UBRRL = (unsigned char)ubrr;                       
     
     UCSRB = (1 << RXEN)|(1 << TXEN);
     UCSRC = (1<<URSEL)|(2<<USBS)|(3<<UCSZ0); // Corrected from 'UCDSRC' to 'UCSRC'
}

// USART transmition function
void USART_transit(unsigned char data)
{
    while(!(UCSRA &(1<<UDRE)));
    UDR = data; 
}


char current_state = CHECK_FOR_PASS;

char check_pass_buffer[4];
char change_pass_buffer[4];
char add_pass_buffer[4];

char pass_index = 0;
char input_complete = 0;

char main_menu[] = "(1.Change)(2.Add)(3.Show)(4.Exit)";
char check_msg[] = "Enter Password:";

int check_msg_len = 17;// length of the check_msg[]
int msg_len = 33; // length of the main_menu[]

int wrong_attempts = 0;


char KEYPAD[4][3] = {
    {'1','2','3'},
    {'4','5','6'},
    {'7','8','9'},
    {'*','0','#'}
};

// Giving LCD command function 
void LCD_command(unsigned char command) {
    PORTC = command; // send command to data pins
    PORTD &= ~(1 << 0); // RS = 0 for command
    PORTD |= (1 << 3); // EN = 1 for enable
    delay_ms(2);
    PORTD &= ~(1 << 3); // EN = 0 for disable
    delay_ms(2);
}   

// Sending data to lcd
void LCD_data(unsigned char data) {
    PORTC = data; // Send data to data pins
    PORTD |= (1 << 0); // RS = 1 for data
    PORTD |= (1 << 3); // EN = 1 for enable
    delay_ms(2);
    PORTD &= ~(1 << 3); // EN = 0 for disable
    delay_ms(2);
}

// Initialization of lcd
void LCD_init() {
    LCD_command(0x38); // 2 lines, 5x7 matrix
    LCD_command(0x0C); // Display on, cursor off
    LCD_command(0x01); // Clear display
    delay_ms(2);
    LCD_command(0x06); // Increment cursor
}

void LCD_clear() {
    LCD_command(0x01); // Clear display
    delay_ms(2); // Delay after clearing the display
}

// Getting whitch key is pressed
char get_key_press() {
    char row, col;
    for(row = 0; row < 4; row++) {
        PORTA = ~(1 << row); // Ground one row at a time
        col = PINA >> 4; // Read the column inputs
        if(col != 0x07) { // If any key is pressed
            if(!(col & 0x01)) return KEYPAD[row][0]; // Check each column
            if(!(col & 0x02)) return KEYPAD[row][1];
            if(!(col & 0x04)) return KEYPAD[row][2];
        }
    }
    return 0; // No key pressed
}

// Sending string to LCD_data
void LCD_data_string(char *data) {
    int i = 0;
    while(data[i] != '\0') {
        LCD_data(data[i]);
        i++;
    }
}

// Writing to eeprom
void eeprom_write(unsigned int addr, unsigned char dat) {
    while(EECR & (1 << EEWE));
    EEAR = addr; // EEPROM address register
    EEDR = dat; // EEPROM data register
    EECR |= (1 << EEMWE); // Master Write enable flag
    EECR |= (1 << EEWE); // Write enable flag
}

// Reading to eeprom
unsigned char eeprom_read(unsigned int addr) {
    while(EECR & (1 << EEWE)); 
    EEAR = addr;
    EECR |= (1 << EERE);
    return EEDR;
}

// Storing new pass(for add_pass field)
void store_password(char *password) {
    int i;
    unsigned int pass_count = eeprom_read(99) - '0'; // Char to int
    unsigned int address = 100 + (pass_count * 4);   
    
    for (i = 0; i < 4; i++) {
        eeprom_write(address + i, password[i]);
    } 
    
    pass_count++;
    eeprom_write(99, pass_count + '0'); // Int to char
}

// Displating all passwords(maximum 6)
void display_passwords() {
    int num;
    int i;
    int j;
    unsigned char pass_count = eeprom_read(99);
    num = pass_count - '0';
    if (pass_count == 0) {
        LCD_clear();
        LCD_data_string("No passwords.");
        return;
    }
    
    for (i = 0; i < num; i++) {
        unsigned int address = 100 + (i * 4);
        if (i % 3 == 0 && i != 0) {
            LCD_command(0xC0);
        }
        for (j = 0; j < 4; j++) {
            char ch = eeprom_read(address + j);
            LCD_data(ch);
        }
        LCD_data(' ');
    }
}

// checking the pass
int check_for_pass(char* entered_pass) {
    int num_passwords = eeprom_read(99) - '0'; // Number of pass
    int i, j;
    

    for (i = 0; i < num_passwords; i++) {
        unsigned int address = 100 + (i * 4); 
        int match = 1;
        

        for (j = 0; j < 4; j++) {
            char stored_digit = eeprom_read(address + j);
            if (stored_digit != entered_pass[j]) {
                match = 0;
                break;
            }
        }
        

        if (match) {
            return 1;
        }
    }
    
    return 0;
}

// Sending pass to USART 
void send_current_pass() {
    int i;
    DDRD.5 = 1;
    PORTD.5 = 0;
    PORTD.5 = 1;
    for (i = 0; i < 4; i++) {
        delay_ms(15);
        USART_transit(check_pass_buffer[i]);
    }
}

// Changing the pass
void change_pass(char* change_pass) {
    int num_passwords = eeprom_read(99) - '0';
    int i, j;
    

    for (i = 0; i < num_passwords; i++) {
        unsigned int address = 100 + (i * 4);
        int match = 1; // If matched
        

        for (j = 0; j < 4; j++) {
            char stored_digit = eeprom_read(address + j);
            if (stored_digit != check_pass_buffer[j]) {
                match = 0;
                break;
            }
        }
        
        if (match) {
            
            for(i = 0 ;i<4 ;++i){
                check_pass_buffer[i] = change_pass[i];
            }
            send_current_pass();
            
            
            for (j = 0; j < 4; j++) {
                eeprom_write(address + j, change_pass[j]);
            }
            return;
        }
    }
    
}

// Turning on the buzzer
void turn_on_buzz_led()
{
    int i;
    unsigned char adc_value;
    
    DDRD |= (1 << DDD4);
    for(i = 0; i < 5; ++i)
    {   
        adc_value = read_adc(7); // Read the ADC value from PORTA7
        PORTB = adc_value; // Outp
        PORTD |= (1 << PORTD4);
        delay_ms(100);
        adc_value = read_adc(7); // Read the ADC value from PORTA7
        PORTB = adc_value; // Outp
        PORTD &=~ ((1 << PORTD4)); 
        delay_ms(100);
    }

    for(i = 0; i < 2; ++i)
    {    
        
        PORTD |= (1 << PORTD4);
        delay_ms(7);
        PORTD &= ~((1 << PORTD4));
        delay_ms(7);
    }
    wrong_attempts = 0; 
}



interrupt [EXT_INT0] void ext_int0_isr(void) {
    char key = get_key_press();
    PORTA = 0xF0;
        if (key && !input_complete) {
            if(current_state == CHECK_FOR_PASS) {    // Checking if the state is CHECK_FOR_PASS
                if (key >= '0' && key <= '9' && pass_index < 4) {
                    check_pass_buffer[pass_index++] = key;
                    LCD_data(key);
                }
                else if(key == '*' && pass_index == 4){ // if the pass_index is 4 waits for "*"
                    if(check_for_pass(check_pass_buffer)){
                        int i;
                        send_current_pass();
                        current_state = MAIN_MENU;
                        LCD_clear();
                        delay_ms(3);
                        for(i = 0;i<msg_len;++i){
                            LCD_data(main_menu[i]);
                        }            
                    }
                    else{
                        int i;
                        pass_index = 0;
                        LCD_clear();
                        for(i = 0;i<check_msg_len;++i){
                            LCD_data(check_msg[i]);
                        }
                        LCD_command(0xC0);
                        wrong_attempts++;
                        if(wrong_attempts == 3){
                              turn_on_buzz_led();
                        }                             
                    } 
                }
                else if(key == '#' && pass_index > 0){
                    pass_index--;
                    LCD_command(0x10);
                    LCD_data(' ');
                    LCD_command(0x10);
                }
            }
        }        
        if (current_state == MAIN_MENU) {
            if (key == '1') {
                delay_ms(10);
                current_state = CHANGE_PASS_MENU;
                pass_index = 0;
                LCD_clear();
                LCD_data_string(" Change Password:");
                LCD_command(0xC1); // Move cursor to the beginning of the second line
                delay_ms(2);

            } else if (key == '2') {         
                current_state = ADD_PASS_MENU;
                pass_index = 0;
                LCD_clear();
                LCD_data_string(" Add Password:");
                LCD_command(0xC1);

            } else if (key == '3') {
                current_state = SHOW_PASS_MENU;
                LCD_clear();
                display_passwords();
                input_complete = 1; // Set flag to wait for '*'
            } else if (key == '4') {
                LCD_clear();
                LCD_data_string("welcome HOME!");
                delay_ms(100);
                current_state = CHECK_FOR_PASS;
                LCD_clear();
                pass_index = 0; // Reset pass_index
                input_complete = 0;
                LCD_clear();
                LCD_data_string("Enter Password:");
                LCD_command(0xC1); 
                  
            }
        } 
        else if (current_state == CHANGE_PASS_MENU) {
            if (key >= '0' && key <= '9' && pass_index < 4) {
                change_pass_buffer[pass_index++] = key;
                LCD_data(key);
                if (pass_index == 4) {
                    input_complete = 1;
                }
            }
            else if(key == '*' && pass_index == 4){
                int i;
                change_pass(change_pass_buffer);
                current_state = MAIN_MENU;
                LCD_clear();
                delay_ms(3);
                for(i = 0;i<msg_len;++i){
                    LCD_data(main_menu[i]);
                }
                delay_ms(3); 
            }  
            else if(key == '#' && pass_index > 0){
                pass_index--;
                LCD_command(0x10);
                LCD_data(' ');
                LCD_command(0x10);
            }
        } 
        else if (current_state == ADD_PASS_MENU) {
            if (key >= '0' && key <= '9' && pass_index < 4) {
                add_pass_buffer[pass_index++] = key;
                LCD_data(key);
                if (pass_index == 4) {
                    input_complete = 1;         
                }
            }
            else if(key == '*' && pass_index == 4){
                int i;
               store_password(add_pass_buffer);
               current_state = MAIN_MENU;
               LCD_clear();
               delay_ms(3);
               for(i = 0;i<msg_len ;++i){
                    LCD_data(main_menu[i]);
               }
               delay_ms(3);
                
            }
            else if(key == '#' && pass_index > 0){                    
                pass_index--;
                LCD_command(0x10);
                LCD_data(' ');
                LCD_command(0x10);
            }
        }
         
        else if (input_complete) {
            if (key == '*') {
                int i;
                input_complete = 0;
                current_state = MAIN_MENU;
                LCD_clear();
                delay_ms(3);
                for (i= 0;i<msg_len;++i) {
                    LCD_data(main_menu[i]);
                }
                delay_ms(3); 
            }
        }   
}


void main() {
    USART_init(MYUBRR);
    adc_init();
    DDRA &= ~(1 << 7); // Configure PORTA7 as input FOR ADC

    DDRA = 0x0F; // Lower nibble as output (rows), upper nibble as input (columns)  
    PORTA = 0xF0;
    
    GICR |= (1 << INT0);
    MCUCR |= (1 << ISC01) | (1 << ISC00);
    

    DDRD |= (1<<0) | (1<<3); // Set PORTD as output for LCD control signals 
    DDRB = 0xFF;
    DDRC = 0xFF; // Set PORTC as output for LCD data
    LCD_init(); // Initialize LCD
    LCD_clear(); // Clear the display
    #asm("sei"); // Enable global interrupts

    if (eeprom_read(99) == 0xFF) { // If uninitialized
        eeprom_write(99, '0');
    }
                       
    LCD_data_string("Enter Password:");
    LCD_command(0xC0); 
            
    while (1) {
            delay_ms(15);
            if(current_state == MAIN_MENU){
                delay_ms(5);
                LCD_command(0x18); // Shift display
            }
    }
}