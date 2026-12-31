
import serial

PORT = "COM6"
BAUD = 9600

try:
    with serial.Serial(PORT, BAUD, timeout=1) as fpga:
        print("Connected to Basys 3 on", PORT)
        print("UART settings: 9600 baud, 8-N-1")
        print("Type a character or word and press Enter.")
        print("Type exit to quit.\n")

        while True:
            message = input("Send: ")

            if message.lower() == "exit":
                break

            fpga.write(message.encode("ascii"))
            print("Sent:", repr(message))

except serial.SerialException as e:
    print("Serial port error:", e)
except UnicodeEncodeError:
    print("Error: Please enter ASCII characters only.")
