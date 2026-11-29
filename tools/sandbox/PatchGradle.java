import java.io.*;
import java.nio.file.*;
import java.util.zip.*;

/**
 * Replaces a byte pattern inside one class entry of a jar. The Gradle distribution used by the
 * local build is patched so its root-directory writability check succeeds under the DSH Windows
 * sandbox, where File.canWrite() reports false for writable low-integrity paths.
 *
 * Usage: java PatchGradle.java <jar> <class-entry> <from-hex> <to-hex> [expected-hits]
 */
public class PatchGradle {
    public static void main(String[] args) throws Exception {
        if (args.length < 4 || args.length > 5) {
            throw new IllegalArgumentException("usage: PatchGradle <jar> <class-entry> <from-hex> <to-hex> [expected-hits]");
        }

        Path jar = Paths.get(args[0]);
        String classEntry = args[1];
        byte[] from = hex(args[2]);
        byte[] to = hex(args[3]);
        int expected = args.length == 5 ? Integer.parseInt(args[4]) : 1;

        if (from.length != to.length) {
            throw new IllegalArgumentException("replacement must have the same length");
        }

        Path tmp = Paths.get(args[0] + ".patched");
        int hits = 0;
        try (ZipFile zf = new ZipFile(jar.toFile());
             ZipOutputStream zo = new ZipOutputStream(Files.newOutputStream(tmp))) {
            var entries = zf.entries();
            while (entries.hasMoreElements()) {
                ZipEntry entry = entries.nextElement();
                byte[] data;
                try (InputStream in = zf.getInputStream(entry)) {
                    data = in.readAllBytes();
                }
                if (entry.getName().equals(classEntry)) {
                    for (int i = 0; i + from.length <= data.length; i++) {
                        boolean match = true;
                        for (int j = 0; j < from.length; j++) {
                            if (data[i + j] != from[j]) {
                                match = false;
                                break;
                            }
                        }
                        if (match) {
                            System.arraycopy(to, 0, data, i, to.length);
                            hits++;
                            System.out.println("patched at class-file offset " + i);
                            i += from.length - 1;
                        }
                    }
                }
                ZipEntry copy = new ZipEntry(entry.getName());
                if (entry.getTime() != -1) {
                    copy.setTime(entry.getTime());
                }
                zo.putNextEntry(copy);
                zo.write(data);
                zo.closeEntry();
            }
        }

        if (hits != expected) {
            Files.deleteIfExists(tmp);
            throw new IllegalStateException("expected " + expected + " patch hit(s), got " + hits);
        }

        Files.move(tmp, jar, StandardCopyOption.REPLACE_EXISTING);
        System.out.println("PATCHED " + jar);
    }

    private static byte[] hex(String value) {
        if ((value.length() & 1) != 0) {
            throw new IllegalArgumentException("hex pattern must have an even length");
        }
        byte[] result = new byte[value.length() / 2];
        for (int i = 0; i < result.length; i++) {
            result[i] = (byte) Integer.parseInt(value.substring(i * 2, i * 2 + 2), 16);
        }
        return result;
    }
}
