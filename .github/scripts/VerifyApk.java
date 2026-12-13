import com.android.apksig.ApkVerifier;
import java.io.File;
import java.security.MessageDigest;
import java.util.HexFormat;

class VerifyApk {
    public static void main(String[] args) throws Exception {
        var result = new ApkVerifier.Builder(new File(args[0])).build().verify();
        if (!result.isVerified() || result.getSignerCertificates().size() != 1) {
            throw new SecurityException("Expected one verified APK signer");
        }
        var signer = result.getSignerCertificates().get(0);
        var hash = MessageDigest.getInstance("SHA-256").digest(signer.getEncoded());
        var fingerprint = HexFormat.of().withUpperCase().formatHex(hash);
        System.out.println("APK signer SHA-256 " + fingerprint);
        if (!fingerprint.equals(System.getenv("CERTIFICATE_SHA256"))
                || signer.getSubjectX500Principal().getName().contains("CN=Android Debug")) {
            throw new SecurityException("Unexpected APK signer");
        }
    }
}
