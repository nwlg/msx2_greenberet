
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.nio.file.Files;

public class UtilTransposeByteData {

    public static void main(String args[]) throws IOException {
        if (args.length != 2) {
            System.out.println("UtilTransposeByteData <inputfile> <column size>");
            System.out.println("Example:");
            System.out.println("UtilTransposeByteData map.dat 16");
            System.exit(1);
        }

        new UtilTransposeByteData(args);
    }


    public UtilTransposeByteData(String args[]) throws IOException {
        //Transposed input file

        File file = new File(args[0]);
        byte[] fileContent = Files.readAllBytes(file.toPath());


        if ((fileContent.length) % Integer.valueOf(args[1]) != 0) {
            System.out.println("Input file size is " + fileContent.length + " bytes and it's not multiple of column size " + args[1] + " bytes" );
        }


        Integer height8x8Tiles = Integer.valueOf(args[1]);
        Integer width8x8Tiles = (fileContent.length)/height8x8Tiles;

        // 32 tiles (64 bytes) per column =>   64bytes|64bytes|64bytes|64bytes|64bytes|...|64bytes
        byte[] transposed_output8x8MapArray = new byte[width8x8Tiles * height8x8Tiles];
        int generatedIndex = 0;
        for (int x=0 ; x<width8x8Tiles ; x++) {
            for (int y=0 ; y<height8x8Tiles ; y++) {
                transposed_output8x8MapArray[generatedIndex++] = fileContent[y*width8x8Tiles + x];
            }
        }
        try (FileOutputStream fos = new FileOutputStream(args[0]+"_"+width8x8Tiles + "X" + height8x8Tiles + "_transposed.dat")) {
            fos.write(transposed_output8x8MapArray);
            // There is no more need for this line since you had created the instance of "fos" inside the try. And this will automatically close the OutputStream
            //fos.close();
        }

        System.out.println("Done.");
    }

}
