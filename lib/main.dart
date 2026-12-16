                  child: Container(
                    margin: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: m ? Colors.green : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.shade900),
                    ),
                    child: Center(
                      child: Text(
                        free ? 'FREE' : '$num',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: m ? Colors.white : Colors.black),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
              onPressed: () => widget.socket.emit('claim_bingo', {'bet': widget.bet, 'marked': marked}),
              child: const Text('🎉 BINGO! (አሸንፌያለሁ)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
        ]),
      ),
    );
  }
}
