import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.google.gson.JsonParseException;
import core.CampaignData;
import core.CampaignService;
import core.OperationResult;
import core.ResultPresenter;
import main.CommandLine;
import main.JsonDataSource;
import main.JsonResultPresenter;
import main.PostgresStore;
import main.TextResultPresenter;

import java.io.IOException;
import java.io.PrintStream;
import java.sql.SQLException;
import java.util.Map;

public final class Main {
    public static void main(String[] arguments) {
        int exitCode = new Main().run(arguments, System.out, System.err);
        if (exitCode != 0) {
            System.exit(exitCode);
        }
    }

    public int run(String[] arguments, PrintStream output, PrintStream errors) {
        try {
            var options = CommandLine.parse(arguments);
            if (options.help()) {
                output.println(CommandLine.usage());
                return 0;
            }
            var database = new PostgresStore();
            if (options.command().equals("submit")) {
                database.submit(options.stage());
                output.println(options.json()
                        ? new Gson().toJson(Map.of("stage_id", options.stage(), "status", "review"))
                        : "Этап " + options.stage() + " передан на согласование (review).");
                return 0;
            }
            JsonObject rows;
            CampaignData data;
            if (options.database()) {
                rows = database.read();
                data = JsonDataSource.decode(rows);
            } else {
                var source = new JsonDataSource(options.data());
                data = source.load();
                rows = options.json() ? source.originalData() : null;
            }
            var service = CampaignService.standard(data);
            OperationResult result =
                    switch (options.command()) {
                        case "brief" -> service.checkBrief(options.order());
                        case "readiness" -> service.checkStageReadiness(options.stage());
                        case "overdue" -> service.findOverdueTasks(options.date(), options.order());
                        case "summary" ->
                                service.buildOrderSummary(options.order(), options.date());
                        case "demo" -> service.demo(options.order(), options.date());
                        default -> throw new IllegalArgumentException("неизвестная команда");
                    };
            ResultPresenter presenter =
                    options.json()
                            ? new JsonResultPresenter(rows)
                            : new TextResultPresenter();
            output.println(presenter.present(result));
            return 0;
        } catch (SQLException error) {
            String message = "40001".equals(error.getSQLState())
                    ? "данные изменились параллельно, повторите проверку"
                    : "проверьте соединение и схему PostgreSQL";
            errors.println("Ошибка БД (" + error.getSQLState() + "): " + message);
            return 2;
        } catch (IOException | IllegalArgumentException | JsonParseException error) {
            errors.println("Ошибка: " + error.getMessage());
            return 2;
        }
    }
}
