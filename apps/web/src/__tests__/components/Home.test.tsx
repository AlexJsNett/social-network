import { describe, it, expect } from "vitest";
import { render, screen } from "@testing-library/react";
import Home from "../../app/page";

/**
 * Пример тестирования React компонентов
 *
 * Этот файл демонстрирует базовые паттерны тестирования компонентов:
 * - Рендеринг компонентов
 * - Проверка наличия элементов
 * - Проверка текстового содержимого
 * - Тестирование интерактивности (кнопки, формы)
 *
 * Использование:
 * 1. Импортируйте ваш компонент
 * 2. Используйте render() для рендеринга
 * 3. Используйте screen для поиска элементов
 * 4. Добавьте assertions для проверки поведения
 */

describe("Home Component", () => {
  it("should render without crashing", () => {
    render(<Home />);
    expect(screen.getByText("Home")).toBeInTheDocument();
  });

  it("should render main element", () => {
    const { container } = render(<Home />);
    const main = container.querySelector("main");
    expect(main).toBeInTheDocument();
  });

  it("should have correct text content", () => {
    render(<Home />);
    expect(screen.getByText("Home")).toBeInTheDocument();
  });
});

/**
 * Пример теста для компонента с пропсами:
 *
 * describe("UserCard Component", () => {
 *   it("should display user name", () => {
 *     const user = { name: "John", email: "john@example.com" };
 *     render(<UserCard user={user} />);
 *     expect(screen.getByText("John")).toBeInTheDocument();
 *   });
 * });
 */

/**
 * Пример теста для интерактивного компонента:
 *
 * describe("Button Component", () => {
 *   it("should call onClick when clicked", async () => {
 *     const handleClick = vi.fn();
 *     const { user } = render(<Button onClick={handleClick}>Click me</Button>);
 *
 *     await user.click(screen.getByRole("button"));
 *     expect(handleClick).toHaveBeenCalledTimes(1);
 *   });
 * });
 */

/**
 * Пример теста для формы:
 *
 * describe("LoginForm Component", () => {
 *   it("should submit form with email and password", async () => {
 *     const handleSubmit = vi.fn();
 *     const { user } = render(<LoginForm onSubmit={handleSubmit} />);
 *
 *     await user.type(screen.getByLabelText("Email"), "test@example.com");
 *     await user.type(screen.getByLabelText("Password"), "password123");
 *     await user.click(screen.getByRole("button", { name: /submit/i }));
 *
 *     expect(handleSubmit).toHaveBeenCalledWith({
 *       email: "test@example.com",
 *       password: "password123",
 *     });
 *   });
 * });
 */
