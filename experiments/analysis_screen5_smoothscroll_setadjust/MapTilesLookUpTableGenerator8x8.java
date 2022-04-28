
import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.List;

/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */

/**
 *
 * @author bitvision
 */
public class MapTilesLookUpTableGenerator8x8 {
    
    public static void main(String args[]) throws IOException{
        new MapTilesLookUpTableGenerator8x8();
    }
    
    
    
    public MapTilesLookUpTableGenerator8x8() throws IOException {
       
       List<Byte> allBytesInFile = new ArrayList<Byte>();
       for (int i=0;i<256;i++){
           int x = (i%32)*8;
           int y = (i/32)*8;
           System.out.println("i:"+i+" x="+x+" y="+y);
//chapuza rapida .... :P
                ByteBuffer b = ByteBuffer.allocate(4);
                b.putInt(x);
                byte[] byteArray = b.array();
                allBytesInFile.add(byteArray[3]);

                ByteBuffer b2 = ByteBuffer.allocate(4);
                b2.putInt(0);
                byteArray = b2.array();
                allBytesInFile.add(byteArray[3]);

                ByteBuffer b3 = ByteBuffer.allocate(4);
                b3.putInt(y);
                byteArray = b3.array();
                allBytesInFile.add(byteArray[3]);

                ByteBuffer b4 = ByteBuffer.allocate(4);
                b4.putInt(2); //BEWARE!!! This is hardcode for VRAM page 2
                byteArray = b4.array();
                allBytesInFile.add(byteArray[3]);

       } 
        
       
        Path path = Paths.get("maplookuptable8x8.dat");
         Files.write(path, toPrimitives(
                 (Byte[])allBytesInFile.toArray(new Byte[]{})
         )
         );
              
       System.out.println("Done.");
               
    }
    
    
    
    private byte[] toPrimitives(Byte[] oBytes)
    {
        byte[] bytes = new byte[oBytes.length];

        for(int i = 0; i < oBytes.length; i++) {
            bytes[i] = oBytes[i];
        }

        return bytes;
    }
    
}
