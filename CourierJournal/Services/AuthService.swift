import Foundation
import CryptoKit

struct User: Codable, Equatable {
    let name: String
    let email: String
}

enum AuthError: LocalizedError {
    case emptyFields
    case invalidEmail
    case shortPassword
    case userExists
    case wrongCredentials

    var errorDescription: String? {
        switch self {
        case .emptyFields: return "Заполните все поля."
        case .invalidEmail: return "Проверьте email."
        case .shortPassword: return "Пароль — минимум 8 символов."
        case .userExists: return "Аккаунт с таким email уже есть."
        case .wrongCredentials: return "Неверный email или пароль."
        }
    }
}

/// Вход и регистрация. Сейчас всё хранится на телефоне,
/// позже сюда можно подставить реализацию с Firebase Auth.
protocol AuthService {
    var currentUser: User? { get }
    /// Последний пользователь, который входил: для входа по Face ID.
    var lastUser: User? { get }
    func signUp(name: String, email: String, password: String) throws -> User
    func signIn(email: String, password: String) throws -> User
    func signInWithoutPassword(_ user: User)
    func signOut()
}

final class LocalAuthService: AuthService {
    static let shared = LocalAuthService()

    private let defaults: UserDefaults
    private let usersKey = "auth.users"
    private let currentKey = "auth.currentEmail"
    private let lastKey = "auth.lastEmail"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var currentUser: User? {
        defaults.string(forKey: currentKey).flatMap { users()[$0] }
    }

    var lastUser: User? {
        defaults.string(forKey: lastKey).flatMap { users()[$0] }
    }

    func signUp(name: String, email: String, password: String) throws -> User {
        let email = normalized(email)
        let name = name.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty, !email.isEmpty, !password.isEmpty else { throw AuthError.emptyFields }
        guard email.contains("@"), email.contains(".") else { throw AuthError.invalidEmail }
        guard password.count >= 8 else { throw AuthError.shortPassword }

        var all = users()
        guard all[email] == nil else { throw AuthError.userExists }

        let user = User(name: name, email: email)
        all[email] = user
        save(all)
        KeychainHelper.save(hash(password), for: email)
        startSession(for: user)
        return user
    }

    func signIn(email: String, password: String) throws -> User {
        let email = normalized(email)
        guard !email.isEmpty, !password.isEmpty else { throw AuthError.emptyFields }
        guard let user = users()[email],
              KeychainHelper.read(email) == hash(password) else {
            throw AuthError.wrongCredentials
        }
        startSession(for: user)
        return user
    }

    func signInWithoutPassword(_ user: User) {
        startSession(for: user)
    }

    func signOut() {
        defaults.removeObject(forKey: currentKey)
    }

    // MARK: - Private

    private func startSession(for user: User) {
        defaults.set(user.email, forKey: currentKey)
        defaults.set(user.email, forKey: lastKey)
    }

    private func users() -> [String: User] {
        guard let data = defaults.data(forKey: usersKey),
              let users = try? JSONDecoder().decode([String: User].self, from: data) else {
            return [:]
        }
        return users
    }

    private func save(_ users: [String: User]) {
        if let data = try? JSONEncoder().encode(users) {
            defaults.set(data, forKey: usersKey)
        }
    }

    private func normalized(_ email: String) -> String {
        email.trimmingCharacters(in: .whitespaces).lowercased()
    }

    /// Храним не сам пароль, а его SHA-256 хэш.
    private func hash(_ password: String) -> String {
        SHA256.hash(data: Data(password.utf8))
            .map { String(format: "%02x", $0) }
            .joined()
    }
}
