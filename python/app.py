import customtkinter as ctk
import requests
import threading
from urllib.parse import urlparse
from tkinter import messagebox


# Configurações do CustomTkinter
ctk.set_appearance_mode("dark")
ctk.set_default_color_theme("green")


class GitHubFollowersApp(ctk.CTk):
    def __init__(self):
        super().__init__()

        # Ícone da janela
        self.wm_iconbitmap("C:/Users/Wilson/Desktop/Estudos/Programacao/JavaScript/following-followers/python/assets/OIG4.ico")
        self.title("GitHub Followverso")
        self.geometry("800x700")     
        self.minsize(650, 600)

        # Variáveis
        self.followers_data = []
        self.following_data = []
        self.not_followed_back = []
        self.not_following_back = []

        # Interface
        self.create_widgets()

    def create_widgets(self):
        # Frame principal
        main_frame = ctk.CTkFrame(self, corner_radius=0)
        main_frame.pack(fill="both", expand=True, padx=20, pady=20)

        # Título com logotipo
        title_frame = ctk.CTkFrame(main_frame, fg_color="transparent")
        title_frame.pack(pady=(10, 20))

        # Logotipo
        try:
            from tkinter import PhotoImage
            logo_img = PhotoImage(file="C:/Users/Wilson/Desktop/Estudos/Programacao/JavaScript/following-followers/python/assets/OIG4.png")
            # Tamanho proporcional à janela
            logo_width = max(48, min(96, int(self.winfo_width() * 0.08)))
            logo_img = logo_img.subsample(max(1, int(logo_img.width() / logo_width)))
            logo_label = ctk.CTkLabel(title_frame, image=logo_img, text="", width=logo_width, height=logo_width)
            logo_label.image = logo_img  # evitar garbage collection
            logo_label.pack(side="left", padx=(0, 16))
        except Exception:
            pass

        title = ctk.CTkLabel(
            title_frame,
            text="GitHub Followverso",
            font=ctk.CTkFont(size=24, weight="bold"),
            text_color="#2ea44f"
        )
        title.pack(side="left")

        # Frame de entrada
        input_frame = ctk.CTkFrame(main_frame)
        input_frame.pack(fill="x", padx=20, pady=10)

        # Label e entrada para URL do perfil
        url_label = ctk.CTkLabel(
            input_frame,
            text="Link do perfil do GitHub:",
            font=ctk.CTkFont(size=13, weight="bold")
        )
        url_label.pack(anchor="w", pady=(10, 5), padx=10)

        self.url_entry = ctk.CTkEntry(
            input_frame,
            placeholder_text="https://github.com/usuario",
            height=40,
            font=ctk.CTkFont(size=12)
        )
        self.url_entry.pack(fill="x", padx=10, pady=(0, 10))

        # Label e entrada para token (opcional)
        token_label = ctk.CTkLabel(
            input_frame,
            text="Token pessoal do GitHub (opcional, recomendado):",
            font=ctk.CTkFont(size=12),
            text_color="gray"
        )
        token_label.pack(anchor="w", pady=(5, 5), padx=10)

        self.token_entry = ctk.CTkEntry(
            input_frame,
            placeholder_text="Personal Access Token (opcional)",
            show="*",
            height=40,
            font=ctk.CTkFont(size=12)
        )
        self.token_entry.pack(fill="x", padx=10, pady=(0, 5))

        # Info sobre token
        token_info = ctk.CTkLabel(
            input_frame,
            text="Para evitar limites da API, gere um token em: https://github.com/settings/tokens",
            font=ctk.CTkFont(size=10),
            text_color="gray",
            wraplength=700
        )
        token_info.pack(anchor="w", pady=(0, 10), padx=10)

        # Botão de comparar
        self.compare_btn = ctk.CTkButton(
            input_frame,
            text="Comparar",
            command=self.start_comparison,
            height=45,
            font=ctk.CTkFont(size=14, weight="bold"),
            fg_color="#2ea44f",
            hover_color="#238636"
        )
        self.compare_btn.pack(fill="x", padx=10, pady=(10, 15))

        # Progress bar
        self.progress = ctk.CTkProgressBar(input_frame, mode="indeterminate")
        self.progress.pack(fill="x", padx=10, pady=(0, 10))
        self.progress.pack_forget()

        # TabView para resultados
        self.tabview = ctk.CTkTabview(main_frame, height=400)
        self.tabview.pack(fill="both", expand=True, padx=20, pady=(10, 20))

        # Criar abas
        self.tab1 = self.tabview.add("Seguidores que você não segue")
        self.tab2 = self.tabview.add("Seguindo que não te seguem")

        # Textbox para tab1
        self.result_text1 = ctk.CTkTextbox(
            self.tab1,
            wrap="word",
            font=ctk.CTkFont(size=12)
        )
        self.result_text1.pack(fill="both", expand=True, padx=10, pady=10)

        # Textbox para tab2
        self.result_text2 = ctk.CTkTextbox(
            self.tab2,
            wrap="word",
            font=ctk.CTkFont(size=12)
        )
        self.result_text2.pack(fill="both", expand=True, padx=10, pady=10)

    def extract_username(self, url):
        """Extrai o username da URL do GitHub"""
        try:
            parsed = urlparse(url)
            if parsed.hostname != "github.com":
                return None
            parts = [p for p in parsed.path.split('/') if p]
            return parts[0] if parts else None
        except:
            return None

    def fetch_all(self, url, token=None):
        """Busca todos os dados paginados da API do GitHub"""
        results = []
        page = 1
        headers = {}
        if token:
            headers['Authorization'] = f'token {token}'

        while True:
            try:
                response = requests.get(
                    f"{url}?per_page=100&page={page}",
                    headers=headers,
                    timeout=10
                )
                
                if response.status_code == 401:
                    raise Exception("Token inválido. Verifique e tente novamente.")
                if response.status_code == 403:
                    raise Exception("Limite de requisições atingido. Use um token pessoal.")
                if response.status_code != 200:
                    raise Exception(f"Erro ao buscar dados: {response.status_code}")

                data = response.json()
                if not isinstance(data, list) or len(data) == 0:
                    break

                results.extend(data)
                if len(data) < 100:
                    break
                page += 1
            except requests.exceptions.RequestException as e:
                raise Exception(f"Erro de conexão: {str(e)}")

        return results

    def compare_data(self, username, token):
        """Realiza a comparação entre followers e following"""
        try:
            # Busca followers e following
            self.followers_data = self.fetch_all(
                f"https://api.github.com/users/{username}/followers",
                token
            )
            self.following_data = self.fetch_all(
                f"https://api.github.com/users/{username}/following",
                token
            )

            # Criar sets para comparação
            followers_set = {user['login'] for user in self.followers_data}
            following_set = {user['login'] for user in self.following_data}

            # Seguidores que você não segue
            self.not_followed_back = [
                user for user in self.followers_data
                if user['login'] not in following_set
            ]

            # Seguindo que não te seguem
            self.not_following_back = [
                user for user in self.following_data
                if user['login'] not in followers_set
            ]

            # Atualizar interface na thread principal
            self.after(0, self.display_results)

        except Exception as e:
            self.after(0, lambda: self.show_error(str(e)))
        finally:
            self.after(0, self.finish_loading)

    def display_results(self):
        """Exibe os resultados nas abas"""
        # Limpar textboxes
        self.result_text1.delete("1.0", "end")
        self.result_text2.delete("1.0", "end")

        # Tab 1: Seguidores que você não segue
        if self.not_followed_back:
            self.result_text1.insert("1.0", f"Total: {len(self.not_followed_back)} usuários\n\n")
            for user in self.not_followed_back:
                self.result_text1.insert("end", f"• {user['login']}\n")
                self.result_text1.insert("end", f"  → https://github.com/{user['login']}\n\n")
        else:
            self.result_text1.insert("1.0", "Nenhum usuário encontrado.")

        # Tab 2: Seguindo que não te seguem
        if self.not_following_back:
            self.result_text2.insert("1.0", f"Total: {len(self.not_following_back)} usuários\n\n")
            for user in self.not_following_back:
                self.result_text2.insert("end", f"• {user['login']}\n")
                self.result_text2.insert("end", f"  → https://github.com/{user['login']}\n\n")
        else:
            self.result_text2.insert("1.0", "Nenhum usuário encontrado.")

    def start_comparison(self):
        """Inicia o processo de comparação"""
        url = self.url_entry.get().strip()
        token = self.token_entry.get().strip()

        username = self.extract_username(url)
        if not username:
            messagebox.showerror(
                "URL Inválida",
                "Por favor, insira uma URL válida do GitHub.\nFormato: https://github.com/usuario"
            )
            return

        # Iniciar loading
        self.compare_btn.configure(state="disabled", text="Buscando...")
        self.progress.pack(fill="x", padx=10, pady=(0, 10))
        self.progress.start()

        # Executar em thread separada
        thread = threading.Thread(
            target=self.compare_data,
            args=(username, token if token else None),
            daemon=True
        )
        thread.start()

    def finish_loading(self):
        """Finaliza o estado de loading"""
        self.progress.stop()
        self.progress.pack_forget()
        self.compare_btn.configure(state="normal", text="Comparar")

    def show_error(self, message):
        """Exibe mensagem de erro"""
        messagebox.showerror("Erro", message)


if __name__ == "__main__":
    app = GitHubFollowersApp()
    app.mainloop()
