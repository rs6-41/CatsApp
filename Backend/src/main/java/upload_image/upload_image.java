package upload_image;

import java.io.*;
import java.nio.file.*;
import java.util.UUID;
import javax.servlet.ServletException;
import javax.servlet.annotation.*;
import javax.servlet.http.*;
import org.json.JSONObject;

@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 20_000_000, maxRequestSize = 50_000_000)
@WebServlet({"/API/upload_image", "/images/*"})
public class upload_image extends HttpServlet {
    private static final Path DIRECTORY = Path.of(System.getenv().getOrDefault("IMAGE_DIR", "/var/www/images"));

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        res.setContentType("application/json; charset=UTF-8");
        Part part = req.getServletPath().equals("/API/upload_image") ? req.getPart("file") : null;
        if (part == null || part.getSize() == 0) {
            res.setStatus(400);
            res.getWriter().write("{\"success\":false,\"error\":\"Missing image\"}");
            return;
        }
        // クライアントのファイル名は保存先に使用しない。
        String filename;
        try (BufferedInputStream in = new BufferedInputStream(part.getInputStream())) {
            in.mark(16);
            byte[] header = in.readNBytes(8);
            in.reset();
            String ext;
            if (header.length == 8 && header[0] == (byte)0xff && header[1] == (byte)0xd8 && header[2] == (byte)0xff) {
                ext = ".jpg";
            } else if (java.util.Arrays.equals(header, new byte[]{(byte)137,80,78,71,13,10,26,10})) {
                ext = ".png";
            } else {
                res.setStatus(415);
                res.getWriter().write("{\"success\":false,\"error\":\"Expected JPEG or PNG\"}");
                return;
            }
            filename = UUID.randomUUID() + ext;
            Files.createDirectories(DIRECTORY);
            Files.copy(in, DIRECTORY.resolve(filename));
        }
        String base = System.getenv("IMAGE_BASE_URL");
        if (base == null || base.isBlank()) {
            base = req.getRequestURL().toString().replaceFirst("/API/upload_image$", "/images");
        }
        res.getWriter().write(new JSONObject().put("success", true)
            .put("url", base.replaceFirst("/+$", "") + "/" + filename).toString());
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        String path = req.getPathInfo();
        if (path == null || !path.matches("/[a-zA-Z0-9_-]+[.](jpg|jpeg|png)")) {
            res.sendError(404);
            return;
        }
        Path file = DIRECTORY.resolve(path.substring(1));
        if (!Files.isRegularFile(file, LinkOption.NOFOLLOW_LINKS)) {
            res.sendError(404);
            return;
        }
        res.setHeader("X-Content-Type-Options", "nosniff");
        res.setContentType(path.endsWith(".png") ? "image/png" : "image/jpeg");
        res.setContentLengthLong(Files.size(file));
        Files.copy(file, res.getOutputStream());
    }
}
